// Case editing, status changes, closing and aid records (docs v1.6) against
// the Firestore emulator (REST, no packages). Run from the repo root:
//   firebase emulators:exec --only firestore --project wasl-test "node tools/rules_tests/cases_rules_test.js"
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

async function query(auth, filters) {
  const res = await fetch(`${BASE}:runQuery`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'aidRecords' }],
      where: { compositeFilter: { op: 'AND', filters: Object.entries(filters).map(([f, v]) => (
        { fieldFilter: { field: { fieldPath: f }, op: 'EQUAL', value: val(v) } })) } },
    } }),
  });
  return res.ok ? 'allow' : `deny(${res.status})`;
}

let failed = 0;
function expect(name, want, got) {
  const ok = got.startsWith(want);
  if (!ok) failed++;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}: ${got}`);
}

const OWNER = 'owner';
const charity = token('charity-1'), other = token('charity-2'), donor = token('donor-1');
const created = new Date('2026-12-01T10:00:00Z');
const firstEntry = { from: null, to: 'new', byUid: 'charity-1', byName: 'الخير', at: created, reason: null };

function household(id, status = 'new', history = [firstEntry], extra = {}) {
  return { path: `households/${id}`, data: {
    caseCode: 'CASE-1', ownerOrgId: 'charity-1', status, fullName: 'محمود',
    nationalIdHash: 'a'.repeat(64), nationalIdLast4: '1234', primaryPhone: '+201012345678',
    address: { governorate: 'cairo', area: 'nasr_city', details: '', housingType: 'rented', rentAmount: 1500 },
    family: { size: 4, members: [] }, assessment: { classification: 'poor' },
    needs: [{ typeId: 'food', description: 'كرتونة', quantity: 1 }],
    previousAid: { received: false }, statusHistory: history,
    createdByUid: 'charity-1', createdAt: created, updatedAt: created, version: 1, ...extra,
  } };
}

// A status step from `from` to `to` on a case whose history is [firstEntry].
function step(id, from, to, { reason = null, by = 'charity-1', version = 2, at = new Date(), history } = {}) {
  const entry = { from, to, byUid: by, byName: 'الخير', at, reason };
  return { path: `households/${id}`, mask: ['status', 'statusHistory', 'updatedAt', 'updatedByUid', 'version'],
    data: { status: to, statusHistory: history ?? [firstEntry, entry], updatedAt: SERVER, updatedByUid: by, version } };
}

function edit(id, data, { by = 'charity-1', version = 2 } = {}) {
  const all = { ...data, updatedAt: SERVER, updatedByUid: by, version };
  return { path: `households/${id}`, mask: Object.keys(all), data: all };
}

function aid(id, extra = {}) {
  return { path: `aidRecords/${id}`, data: {
    caseId: 'h-new', orgId: 'charity-1', type: 'food', quantity: 1, value: 500,
    date: new Date(), deliveredByUid: 'charity-1', deliveredByName: 'الخير',
    deliveryMethod: 'in_person', proofUrl: null, proofPublicId: null, notes: null,
    supersedes: null, createdAt: SERVER, ...extra,
  } };
}

function publicCase(id, status = 'published') {
  return { path: `publicCases/${id}`, data: {
    ownerOrgId: 'charity-1', orgName: 'الخير', orgLogoUrl: null, title: 'أسرة تحتاج إيجار',
    story: 'أسرة من خمسة أفراد متأخرة في سداد الإيجار منذ شهرين.', category: 'housing',
    governorate: 'cairo', area: 'nasr_city', requiredAmount: 3000,
    payment: { bankName: '', bankAccountNumber: '', note: 'إنستاباي' }, status,
    publishedByUid: 'charity-1', publishedAt: created, updatedAt: created,
  } };
}
const closePublic = (id) => ({ path: `publicCases/${id}`, mask: ['status', 'updatedAt'],
  data: { status: 'closed', updatedAt: SERVER } });

(async () => {
  await commit(OWNER, [
    { path: 'users/charity-1', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'approved' } } },
    { path: 'users/charity-2', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'approved' } } },
    { path: 'users/donor-1', data: { accountType: 'DONOR', status: 'active' } },
    household('h-new'), household('h-rev', 'under_review'), household('h-appr', 'approved'),
    household('h-arch', 'archived'), household('h-appr2', 'approved'), household('h-rej', 'rejected'),
    publicCase('h-appr'), publicCase('h-new'), publicCase('h-closed', 'closed'),
    household('h-closed', 'completed'),
  ]);

  // ---- Status changes (HH-8) ----
  expect('owner moves new → under_review', 'allow', await commit(charity, [step('h-new', 'new', 'under_review')]));
  expect('jump under_review → completed', 'deny', await commit(charity, [step('h-rev', 'under_review', 'completed')]));
  expect('reject without reason', 'deny', await commit(charity, [step('h-rev', 'under_review', 'rejected')]));
  expect('other charity changes status', 'deny', await commit(other, [step('h-rev', 'under_review', 'accepted', { by: 'charity-2' })]));
  expect('donor changes status', 'deny', await commit(donor, [step('h-rev', 'under_review', 'accepted', { by: 'donor-1' })]));
  expect('version not bumped', 'deny', await commit(charity, [step('h-rev', 'under_review', 'accepted', { version: 1 })]));
  expect('history rewritten', 'deny', await commit(charity, [step('h-rev', 'under_review', 'accepted', {
    history: [{ ...firstEntry, byName: 'x' }, { from: 'under_review', to: 'accepted', byUid: 'charity-1', byName: 'الخير', at: new Date(), reason: null }] })]));
  expect('entry dated yesterday', 'deny', await commit(charity, [step('h-rev', 'under_review', 'accepted', { at: new Date(Date.now() - 86400000) })]));
  expect('status change with extra field', 'deny', await commit(charity, [{
    ...step('h-rev', 'under_review', 'accepted'),
    mask: ['status', 'statusHistory', 'updatedAt', 'updatedByUid', 'version', 'fullName'],
    data: { ...step('h-rev', 'under_review', 'accepted').data, fullName: 'x' } }]));
  expect('reject with reason', 'allow', await commit(charity, [step('h-rev', 'under_review', 'rejected', { reason: 'دخل كافي' })]));

  // ---- Closing closes the public copy (HH-9) ----
  expect('close public copy while case open', 'deny', await commit(charity, [closePublic('h-new')]));
  expect('complete approved case + close public copy', 'allow', await commit(charity, [
    step('h-appr', 'approved', 'completed'), closePublic('h-appr')]));
  expect('reopen closed public copy', 'deny', await commit(charity, [{ path: 'publicCases/h-appr',
    mask: ['status', 'updatedAt'], data: { status: 'published', updatedAt: SERVER } }]));
  expect('publish a closed case', 'deny', await commit(charity, [{ ...publicCase('h-rej'),
    data: { ...publicCase('h-rej').data, publishedAt: SERVER, updatedAt: SERVER } }]));
  expect('archive without reason', 'deny', await commit(charity, [step('h-appr2', 'approved', 'archived')]));
  expect('archive with reason', 'allow', await commit(charity, [step('h-appr2', 'approved', 'archived', { reason: 'انتقلت الأسرة' })]));

  // ---- Editing (HH-7) ----
  const address = { governorate: 'giza', area: 'dokki', details: 'شارع', housingType: 'owned', rentAmount: null };
  expect('owner edits address and needs', 'allow', await commit(charity, [edit('h-new',
    { address, needs: [], primaryPhone: '+201112223334' }, { version: 3 })]));
  expect('edit the national id hash', 'deny', await commit(charity, [edit('h-new', { nationalIdHash: 'b'.repeat(64) }, { version: 4 })]));
  expect('edit the name', 'deny', await commit(charity, [edit('h-new', { fullName: 'x' }, { version: 4 })]));
  expect('edit with stale version', 'deny', await commit(charity, [edit('h-new', { address }, { version: 3 })]));
  expect('other charity edits', 'deny', await commit(other, [edit('h-new', { address }, { by: 'charity-2', version: 4 })]));
  expect('edit an archived case', 'deny', await commit(charity, [edit('h-arch', { address })]));
  expect('delete a case', 'deny', await (async () => {
    const res = await fetch(`${BASE}/households/h-new`, { method: 'DELETE', headers: { Authorization: `Bearer ${charity}` } });
    return res.ok ? 'allow' : `deny(${res.status})`; })());

  // ---- Aid records (AID-7) ----
  expect('owner records aid', 'allow', await commit(charity, [aid('a1')]));
  expect('correction of a1', 'allow', await commit(charity, [aid('a2', { supersedes: 'a1', value: 450 })]));
  expect('correction pointing at another case', 'deny', await commit(charity, [aid('a3', { caseId: 'h-rev', supersedes: 'a1' })]));
  expect('aid without value or quantity', 'deny', await commit(charity, [aid('a4', { value: null, quantity: null })]));
  expect('aid with zero value', 'deny', await commit(charity, [aid('a5', { value: 0 })]));
  expect('aid for another charity case', 'deny', await commit(other, [aid('a6', { orgId: 'charity-2', deliveredByUid: 'charity-2' })]));
  expect('aid on an archived case', 'deny', await commit(charity, [aid('a7', { caseId: 'h-arch' })]));
  expect('aid dated next week', 'deny', await commit(charity, [aid('a8', { date: new Date(Date.now() + 7 * 86400000) })]));
  expect('aid with an unknown field', 'deny', await commit(charity, [aid('a9', { extra: 1 })]));
  expect('edit an aid record', 'deny', await commit(charity, [{ path: 'aidRecords/a1', mask: ['value'], data: { value: 1 } }]));
  expect('owner lists case aid', 'allow', await query(charity, { orgId: 'charity-1', caseId: 'h-new' }));
  expect('other charity lists it', 'deny', await query(other, { orgId: 'charity-1', caseId: 'h-new' }));

  console.log(failed ? `${failed} FAILED` : 'ALL PASSED');
  process.exit(failed ? 1 : 0);
})();
