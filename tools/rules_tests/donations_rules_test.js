// Donation review rules against the Firestore emulator (REST, no packages).
// Run from the repo root:
//   firebase emulators:exec --only firestore --project wasl-test "node tools/rules_tests/donations_rules_test.js"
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
  return { mapValue: { fields: fields(v) } };
}
const fields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, val(v)]));
const SERVER = Symbol('server');

// write = { path, data, mask?: [keys] (update only those), exists?: bool }
function toWrite({ path, data, mask, exists }) {
  const plain = {}, transforms = [];
  for (const [k, v] of Object.entries(data)) {
    if (v === SERVER) transforms.push({ fieldPath: k, setToServerValue: 'REQUEST_TIME' });
    else plain[k] = v;
  }
  const w = { update: { name: NAME(path), fields: fields(plain) } };
  if (mask) w.updateMask = { fieldPaths: mask.filter((k) => data[k] !== SERVER) };
  if (transforms.length) w.updateTransforms = transforms;
  if (exists !== undefined) w.currentDocument = { exists };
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

async function query(auth, orgId, status) {
  const res = await fetch(`${BASE}:runQuery`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'donations' }],
      where: { compositeFilter: { op: 'AND', filters: [
        { fieldFilter: { field: { fieldPath: 'orgId' }, op: 'EQUAL', value: val(orgId) } },
        { fieldFilter: { field: { fieldPath: 'status' }, op: 'EQUAL', value: val(status) } },
      ] } },
    } }),
  });
  return res.ok ? 'allow' : `deny(${res.status})`;
}

const OWNER = 'owner';
const charity = token('charity-1'), other = token('charity-2'), donor = token('donor-1');
const sha = (c) => c.repeat(64);

const donation = (id, amount, extra = {}) => ({
  path: `donations/${id}`, data: {
    donorUid: 'donor-1', donorName: 'Ali', caseId: 'case-1', caseCode: 'CASE-00001',
    orgId: 'charity-1', amount, currency: 'EGP', status: 'pending_review',
    proofUrl: 'https://res.cloudinary.com/x.jpg', proofSha256: sha(id[1]),
    createdAt: new Date(), ...extra,
  },
});
const confirmWrite = (id) => ({
  path: `donations/${id}`, mask: ['status', 'reviewedByUid', 'reviewedAt'],
  data: { status: 'confirmed', reviewedByUid: 'charity-1', reviewedAt: SERVER },
});
const funding = (id, collected, count, extra = {}) => ({
  path: 'caseFunding/case-1', data: {
    orgId: 'charity-1', collectedAmount: collected, confirmedCount: count,
    lastDonationId: id, updatedAt: SERVER, ...extra,
  },
});

let failed = 0;
async function expect(name, want, got) {
  const ok = got.startsWith(want);
  if (!ok) failed++;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}: ${got}`);
}

(async () => {
  await commit(OWNER, [
    { path: 'users/charity-1', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'approved' } } },
    { path: 'users/charity-2', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'approved' } } },
    { path: 'users/donor-1', data: { accountType: 'DONOR', status: 'active' } },
    { path: 'households/case-1', data: { ownerOrgId: 'charity-1', caseCode: 'CASE-00001' } },
    donation('d1', 500), donation('d2', 250.5), donation('d3', 100), donation('d4', 100),
  ]);

  await expect('charity lists its pending donations', 'allow', await query(charity, 'charity-1', 'pending_review'));
  await expect('other charity lists charity-1 donations', 'deny', await query(other, 'charity-1', 'pending_review'));

  await expect('confirm without funding write', 'deny', await commit(charity, [confirmWrite('d1')]));
  await expect('confirm with wrong amount', 'deny', await commit(charity, [confirmWrite('d1'), funding('d1', 600, 1)]));
  await expect('other charity confirms', 'deny', await commit(other, [
    { ...confirmWrite('d1'), data: { ...confirmWrite('d1').data, reviewedByUid: 'charity-2' } },
    funding('d1', 500, 1)]));
  await expect('donor confirms own donation', 'deny', await commit(donor, [
    { ...confirmWrite('d1'), data: { ...confirmWrite('d1').data, reviewedByUid: 'donor-1' } },
    funding('d1', 500, 1)]));
  await expect('funding raised with no donation change', 'deny', await commit(charity, [funding('d1', 500, 1)]));
  await expect('confirm changes the amount too', 'deny', await commit(charity, [
    { ...confirmWrite('d1'), mask: ['status', 'reviewedByUid', 'reviewedAt', 'amount'], data: { ...confirmWrite('d1').data, amount: 5000 } },
    funding('d1', 5000, 1)]));

  await expect('charity confirms d1 (first, creates funding)', 'allow', await commit(charity, [confirmWrite('d1'), funding('d1', 500, 1)]));
  await expect('confirm d1 again', 'deny', await commit(charity, [confirmWrite('d1'), funding('d1', 1000, 2)]));
  await expect('two donations, one funding write', 'deny', await commit(charity, [confirmWrite('d2'), confirmWrite('d3'), funding('d2', 750.5, 2)]));
  await expect('charity confirms d2 (adds 250.5)', 'allow', await commit(charity, [confirmWrite('d2'), funding('d2', 750.5, 2)]));

  const reject = (id, reason) => ({ path: `donations/${id}`, mask: ['status', 'reviewedByUid', 'reviewedAt', 'rejectReason'],
    data: { status: 'rejected', reviewedByUid: 'charity-1', reviewedAt: SERVER, rejectReason: reason } });
  await expect('reject with a 2-char reason', 'deny', await commit(charity, [reject('d3', 'no')]));
  await expect('other charity rejects', 'deny', await commit(other, [{ ...reject('d3', 'not received'), data: { ...reject('d3', 'x').data, reviewedByUid: 'charity-2', rejectReason: 'not received' } }]));
  await expect('charity rejects d3 with reason', 'allow', await commit(charity, [reject('d3', 'المبلغ لم يصل')]));
  await expect('confirm a rejected donation', 'deny', await commit(charity, [confirmWrite('d3'), funding('d3', 850.5, 3)]));
  await expect('reject a confirmed donation', 'deny', await commit(charity, [reject('d1', 'changed my mind')]));

  // Donor submits: donation + proof in one batch.
  const submit = (id, s, extra = {}) => {
    const d = donation(id, 300, { proofSha256: s, createdAt: SERVER, ...extra });
    return [d, { path: `donationProofs/${s}`, data: { donationId: id, donorUid: 'donor-1', createdAt: SERVER } }];
  };
  await expect('donor submits donation + proof', 'allow', await commit(donor, submit('n1', sha('a'))));
  await expect('donor reuses the same receipt', 'deny', await commit(donor, submit('n2', sha('a'))));
  await expect('donor submits already confirmed', 'deny', await commit(donor, submit('n3', sha('b'), { status: 'confirmed' })));
  await expect('donor sends to the wrong charity', 'deny', await commit(donor, submit('n4', sha('c'), { orgId: 'charity-2' })));
  await expect('charity fakes a donor donation', 'deny', await commit(charity, submit('n5', sha('d'))));

  console.log(failed ? `\n${failed} FAILED` : '\nALL PASSED');
  process.exit(failed ? 1 : 0);
})();
