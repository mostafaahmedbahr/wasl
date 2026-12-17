// Abuse report rules and the admin overview reads (docs v1.11, REP-1..5,
// ADM-1) against the Firestore emulator (REST, no packages). Run from the
// repo root:
//   firebase emulators:exec --only firestore --project wasl-test "node tools/rules_tests/abuse_reports_rules_test.js"
const P = 'wasl-test';
const BASE = `http://127.0.0.1:8080/v1/projects/${P}/databases/(default)/documents`;
const NAME = (path) => `projects/${P}/databases/(default)/documents/${path}`;

const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
function token(uid, extra = {}) {
  const now = Math.floor(Date.now() / 1000);
  return `${b64({ alg: 'none', typ: 'JWT' })}.${b64({
    sub: uid, user_id: uid, iss: `https://securetoken.google.com/${P}`, aud: P,
    iat: now, exp: now + 3600, auth_time: now, email: `${uid}@x.test`,
    firebase: { sign_in_provider: 'password' }, ...extra,
  })}.`;
}

function val(v) {
  if (v === null) return { nullValue: null };
  if (typeof v === 'string') return { stringValue: v };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (Number.isInteger(v)) return { integerValue: String(v) };
  if (typeof v === 'number') return { doubleValue: v };
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(val) } };
  return { mapValue: { fields: fields(v) } };
}
const fields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, val(v)]));
const SERVER = Symbol('server');

// write = { path, data, mask?: [keys] (keys missing from data are deleted) }
function toWrite({ path, data, mask }) {
  const plain = {}, transforms = [];
  for (const [k, v] of Object.entries(data)) {
    if (v === SERVER) transforms.push({ fieldPath: k, setToServerValue: 'REQUEST_TIME' });
    else plain[k] = v;
  }
  const w = { update: { name: NAME(path), fields: fields(plain) } };
  if (mask) w.updateMask = { fieldPaths: mask.filter((k) => data[k] !== SERVER) };
  if (transforms.length) w.updateTransforms = transforms;
  return w;
}

async function commit(auth, writes) {
  const res = await fetch(`${BASE}:commit`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ writes: writes.map(toWrite) }),
  });
  return res.ok ? 'allow' : `deny(${res.status})`;
}

async function query(auth, collectionId, filters = {}, extra = {}) {
  const all = Object.entries(filters).map(([k, v]) => (
    { fieldFilter: { field: { fieldPath: k }, op: 'EQUAL', value: val(v) } }));
  const where = all.length === 0 ? undefined
    : all.length === 1 ? all[0] : { compositeFilter: { op: 'AND', filters: all } };
  const res = await fetch(`${BASE}:runQuery`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredQuery: { from: [{ collectionId }], where, ...extra } }),
  });
  return res.ok ? 'allow' : `deny(${res.status})`;
}

// ADM-1: count() over a query, as the overview tab runs it.
async function count(auth, collectionId, filters = {}) {
  const all = Object.entries(filters).map(([k, v]) => (
    { fieldFilter: { field: { fieldPath: k }, op: 'EQUAL', value: val(v) } }));
  const where = all.length === 0 ? undefined
    : all.length === 1 ? all[0] : { compositeFilter: { op: 'AND', filters: all } };
  const res = await fetch(`${BASE}:runAggregationQuery`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredAggregationQuery: {
      structuredQuery: { from: [{ collectionId }], where },
      aggregations: [{ alias: 'n', count: {} }],
    } }),
  });
  return res.ok ? 'allow' : `deny(${res.status})`;
}

async function getDoc(auth, path) {
  const res = await fetch(`${BASE}/${path}`, { headers: { Authorization: `Bearer ${auth}` } });
  return res.ok || res.status === 404 ? 'allow' : `deny(${res.status})`;
}

let failed = 0;
function expect(name, want, got) {
  const ok = got.startsWith(want);
  if (!ok) failed++;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}: ${got}`);
}

const OWNER = 'owner';

const publicCase = { ownerOrgId: 'charity-1', orgName: 'جمعية الخير', title: 'علاج طفل',
  story: 'قصة', status: 'published', category: 'medical', requiredAmount: 5000 };

const report = (extra = {}) => ({
  reporterUid: 'donor-1', reporterName: 'أحمد علي', targetType: 'case', targetId: 'case-1',
  caseId: 'case-1', caseTitle: 'علاج طفل', orgId: 'charity-1', orgName: 'جمعية الخير',
  reason: 'fraud', details: 'الأرقام مش مظبوطة', status: 'open', createdAt: SERVER, ...extra,
});
const send = (id, extra) => [{ path: `abuseReports/${id}`, data: report(extra) }];
const decide = (id, by, extra = {}) => ({ path: `abuseReports/${id}`,
  mask: ['status', 'resolutionNote', 'reviewedByUid', 'reviewedAt', ...Object.keys(extra)],
  data: { status: 'resolved', resolutionNote: 'تم التواصل مع الجمعية', reviewedByUid: by, reviewedAt: SERVER, ...extra } });

(async () => {
  await commit(OWNER, [
    { path: 'users/donor-1', data: { accountType: 'DONOR', status: 'active', displayName: 'أحمد علي' } },
    { path: 'users/donor-2', data: { accountType: 'DONOR', status: 'active', displayName: 'منى' } },
    { path: 'users/donor-off', data: { accountType: 'DONOR', status: 'suspended', displayName: 'عمر' } },
    { path: 'users/charity-1', data: { accountType: 'CHARITY_ORG', status: 'active',
      organizationProfile: { status: 'approved', nameAr: 'جمعية الخير' } } },
    { path: 'users/admin-1', data: { accountType: 'ADMIN_FOR_APP', status: 'active', displayName: 'مدير' } },
    { path: 'publicCases/case-1', data: publicCase },
    { path: 'abuseReports/donor-2_case_case-1', data: { ...report({ reporterUid: 'donor-2',
      reporterName: 'منى', createdAt: new Date() }) } },
  ]);

  const donor = token('donor-1'), donor2 = token('donor-2'), off = token('donor-off');
  const charity = token('charity-1'), admin = token('admin-1');
  const caseId = 'donor-1_case_case-1', orgId = 'donor-1_charity_charity-1';

  // REP-1/3: sending.
  expect('wrong id for the target', 'deny', await commit(donor, send('donor-1_case_other')));
  expect('id in another donor\'s name', 'deny', await commit(donor, send('donor-2_case_case-1x')));
  expect('reporter name not the profile name', 'deny', await commit(donor, send(caseId, { reporterName: 'اسم تاني' })));
  expect('case title not the case', 'deny', await commit(donor, send(caseId, { caseTitle: 'عنوان تاني' })));
  expect('charity not the case owner', 'deny', await commit(donor, send(caseId, { orgId: 'charity-9' })));
  expect('unknown reason', 'deny', await commit(donor, send(caseId, { reason: 'spam' })));
  expect('"other" with short details', 'deny', await commit(donor, send(caseId, { reason: 'other', details: 'قصير' })));
  expect('details over 500', 'deny', await commit(donor, send(caseId, { details: 'x'.repeat(501) })));
  expect('starts resolved', 'deny', await commit(donor, send(caseId, { status: 'resolved' })));
  expect('extra field', 'deny', await commit(donor, send(caseId, { phone: '01012345678' })));
  expect('case that does not exist', 'deny', await commit(donor, send('donor-1_case_nope', { targetId: 'nope', caseId: 'nope' })));
  expect('suspended donor', 'deny', await commit(off, send('donor-off_case_case-1', { reporterUid: 'donor-off', reporterName: 'عمر' })));
  expect('charity reports', 'deny', await commit(charity, send('charity-1_case_case-1', { reporterUid: 'charity-1', reporterName: '' })));
  expect('donor reports the case', 'allow', await commit(donor, send(caseId)));
  expect('charity target pointing at the case id', 'deny', await commit(donor, send('donor-1_charity_case-1', { targetType: 'charity', targetId: 'case-1' })));
  const noDetails = report({ targetType: 'charity', targetId: 'charity-1', reason: 'inappropriate' });
  delete noDetails.details;
  expect('donor reports the charity, no details', 'allow', await commit(donor, [{ path: `abuseReports/${orgId}`, data: noDetails }]));
  // REP-2: once per target.
  expect('second report on the same case', 'deny', await commit(donor, send(caseId, { reason: 'duplicate' })));

  // REP-4: reading.
  expect('donor reads own report', 'allow', await getDoc(donor, `abuseReports/${caseId}`));
  expect('donor checks a report not sent yet', 'allow', await getDoc(donor2, 'abuseReports/donor-2_charity_charity-1'));
  expect('donor reads another donor\'s report', 'deny', await getDoc(donor2, `abuseReports/${caseId}`));
  expect('charity reads a report about it', 'deny', await getDoc(charity, `abuseReports/${caseId}`));
  expect('charity lists reports about it', 'deny', await query(charity, 'abuseReports', { orgId: 'charity-1' }));
  expect('donor lists reports', 'deny', await query(donor, 'abuseReports', { reporterUid: 'donor-1' }));
  expect('admin lists the newest reports', 'allow', await query(admin, 'abuseReports', {},
    { orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }], limit: 200 }));

  // REP-5: deciding.
  expect('donor resolves own report', 'deny', await commit(donor, [decide(caseId, 'donor-1')]));
  expect('charity dismisses it', 'deny', await commit(charity, [decide(caseId, 'charity-1', { status: 'dismissed' })]));
  expect('admin decides in someone else\'s name', 'deny', await commit(admin, [decide(caseId, 'donor-1')]));
  expect('admin note too short', 'deny', await commit(admin, [decide(caseId, 'admin-1', { resolutionNote: 'ok' })]));
  expect('admin decides and edits the reason', 'deny', await commit(admin, [decide(caseId, 'admin-1', { reason: 'other' })]));
  expect('admin reopens nothing (status open)', 'deny', await commit(admin, [decide(caseId, 'admin-1', { status: 'open' })]));
  expect('admin resolves', 'allow', await commit(admin, [decide(caseId, 'admin-1')]));
  expect('second decision', 'deny', await commit(admin, [decide(caseId, 'admin-1', { status: 'dismissed' })]));
  expect('nobody deletes', 'deny', await fetch(`${BASE}/abuseReports/${orgId}`,
    { method: 'DELETE', headers: { Authorization: `Bearer ${admin}` } }).then((r) => (r.ok ? 'allow' : `deny(${r.status})`)));

  // ADM-1/2: the overview reads.
  expect('admin counts charities', 'allow', await count(admin, 'users', { accountType: 'CHARITY_ORG' }));
  expect('admin counts approved charities', 'allow', await count(admin, 'users', { accountType: 'CHARITY_ORG', 'organizationProfile.status': 'approved' }));
  expect('admin counts households', 'allow', await count(admin, 'households'));
  expect('admin counts confirmed donations', 'allow', await count(admin, 'donations', { status: 'confirmed' }));
  expect('admin counts received in-kind offers', 'allow', await count(admin, 'inKindOffers', { status: 'received' }));
  expect('admin counts open reports', 'allow', await count(admin, 'abuseReports', { status: 'open' }));
  expect('admin reads the latest reviewed donations', 'allow', await query(admin, 'donations', {},
    { orderBy: [{ field: { fieldPath: 'reviewedAt' }, direction: 'DESCENDING' }], limit: 200 }));
  expect('donor counts users', 'deny', await count(donor, 'users', { accountType: 'CHARITY_ORG' }));
  expect('charity counts all donations', 'deny', await count(charity, 'donations', { status: 'confirmed' }));
  expect('charity counts reports', 'deny', await count(charity, 'abuseReports', { status: 'open' }));

  console.log(failed ? `\n${failed} FAILED` : '\nALL PASSED');
  process.exit(failed ? 1 : 0);
})();
