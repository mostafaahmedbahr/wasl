// identityLookup + editRequests (docs v1.8, OWN-1..6) against the Firestore
// emulator (REST, no packages). Run from the repo root:
//   firebase emulators:exec --only firestore --project wasl-test "node tools/rules_tests/edit_requests_rules_test.js"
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


async function getDoc(auth, path) {
  const res = await fetch(`${BASE}/${path}`, { headers: { Authorization: `Bearer ${auth}` } });
  return res.ok || res.status === 404 ? 'allow' : `deny(${res.status})`;
}

async function query(auth, collectionId, filters) {
  const res = await fetch(`${BASE}:runQuery`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId }],
      ...(Object.keys(filters).length ? { where: { compositeFilter: { op: 'AND', filters: Object.entries(filters).map(([f, v]) => (
        { fieldFilter: { field: { fieldPath: f }, op: 'EQUAL', value: val(v) } })) } } } : {}),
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
const owner = token('charity-1'), other = token('charity-2'), pending = token('charity-3');
const donor = token('donor-1'), admin = token('admin-1');
const HASH = 'a'.repeat(64), HASH2 = 'b'.repeat(64);
const old = new Date(Date.now() - 80 * 3600 * 1000);

function household(id, extra = {}) {
  return { path: `households/${id}`, data: {
    caseCode: 'CASE-00001', ownerOrgId: 'charity-1', status: 'approved', fullName: 'محمود',
    nationalIdHash: HASH, nationalIdLast4: '1234', createdByUid: 'charity-1',
    createdAt: old, updatedAt: old, version: 1, ...extra,
  } };
}

function lookup(hash, id, entry = {}, extra = {}) {
  return { path: `identityLookup/${hash}`, mask: [`owners.\`${id}\``, 'lastHouseholdId', 'updatedAt', ...Object.keys(extra)], data: {
    owners: { [id]: { ownerOrgId: 'charity-1', caseCode: 'CASE-00001', ...entry } },
    lastHouseholdId: id, updatedAt: SERVER, ...extra,
  } };
}

function request(id, extra = {}) {
  return { path: `editRequests/${id}`, data: {
    householdId: 'h1', caseCode: 'CASE-00001', nationalIdHash: HASH, ownerOrgId: 'charity-1',
    requesterOrgId: 'charity-2', requesterOrgName: 'جمعية النور', requesterUid: 'charity-2',
    note: 'رقم التليفون اتغير للرقم الجديد', reason: 'الأسرة بلغتنا', status: 'new',
    parentRequestId: null, createdAt: SERVER, updatedAt: SERVER, ...extra,
  } };
}

function decide(id, status, { by = 'charity-1', admin: byAdmin = false, note = '' } = {}) {
  return { path: `editRequests/${id}`, mask: ['status', 'decisionNote', 'decidedByUid', 'decidedByAdmin', 'decidedAt', 'updatedAt'],
    data: { status, decisionNote: note, decidedByUid: by, decidedByAdmin: byAdmin, decidedAt: SERVER, updatedAt: SERVER } };
}

(async () => {
  await commit(OWNER, [
    { path: 'users/charity-1', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'approved' } } },
    { path: 'users/charity-2', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'approved' } } },
    { path: 'users/charity-3', data: { accountType: 'CHARITY_ORG', status: 'active', organizationProfile: { status: 'pending' } } },
    { path: 'users/donor-1', data: { accountType: 'DONOR', status: 'active' } },
    { path: 'users/admin-1', data: { accountType: 'ADMIN_FOR_APP', status: 'active' } },
    household('h1'), household('h2', { caseCode: 'CASE-00002' }),
    household('h-other', { ownerOrgId: 'charity-2', caseCode: 'CASE-00009', nationalIdHash: HASH2, createdByUid: 'charity-2' }),
  ]);

  // ---- identityLookup ----
  expect('owner writes its lookup entry', 'allow', await commit(owner, [lookup(HASH, 'h1')]));
  expect('owner rewrites the same entry', 'allow', await commit(owner, [lookup(HASH, 'h1')]));
  expect('entry with the wrong case code', 'deny', await commit(owner, [lookup(HASH, 'h2', { caseCode: 'CASE-9' })]));
  expect('entry under another hash', 'deny', await commit(owner, [lookup(HASH2, 'h1')]));
  expect('other charity writes an entry for h1', 'deny', await commit(other, [lookup(HASH, 'h1')]));
  expect('claim a household for another org', 'deny', await commit(other, [lookup(HASH2, 'h-other', { ownerOrgId: 'charity-1', caseCode: 'CASE-00009' })]));
  expect('other charity adds its own entry', 'allow', await commit(other, [lookup(HASH2, 'h-other', { ownerOrgId: 'charity-2', caseCode: 'CASE-00009' })]));
  expect('extra field on lookup', 'deny', await commit(owner, [lookup(HASH, 'h1', {}, { note: 'x' })]));
  expect('approved charity gets a lookup', 'allow', await getDoc(other, `identityLookup/${HASH}`));
  expect('pending charity gets a lookup', 'deny', await getDoc(pending, `identityLookup/${HASH}`));
  expect('donor gets a lookup', 'deny', await getDoc(donor, `identityLookup/${HASH}`));
  expect('anyone lists lookups', 'deny', await query(other, 'identityLookup', {}));

  // ---- editRequests: create ----
  expect('other charity sends a request', 'allow', await commit(other, [request('r1')]));
  expect('owner requests its own case', 'deny', await commit(owner, [request('r2', { requesterOrgId: 'charity-1', requesterUid: 'charity-1' })]));
  expect('request for a household not in lookup', 'deny', await commit(other, [request('r3', { householdId: 'h2', caseCode: 'CASE-00002' })]));
  expect('request with the wrong owner', 'deny', await commit(other, [request('r4', { ownerOrgId: 'charity-3' })]));
  expect('request without reason', 'deny', await commit(other, [request('r5', { reason: '' })]));
  expect('request with a raw national id', 'deny', await commit(other, [request('r6', { nationalId: '29001011234567' })]));
  expect('request already approved', 'deny', await commit(other, [request('r7', { status: 'approved' })]));
  expect('pending charity sends a request', 'deny', await commit(pending, [request('r8', { requesterOrgId: 'charity-3', requesterUid: 'charity-3' })]));
  expect('donor sends a request', 'deny', await commit(donor, [request('r9', { requesterOrgId: 'donor-1', requesterUid: 'donor-1' })]));
  expect('resubmit under a parent not in clarification', 'deny', await commit(other, [request('r10', { parentRequestId: 'r1' })]));

  // ---- editRequests: read ----
  expect('owner lists its inbox', 'allow', await query(owner, 'editRequests', { ownerOrgId: 'charity-1' }));
  expect('requester lists sent', 'allow', await query(other, 'editRequests', { requesterOrgId: 'charity-2' }));
  expect('third charity lists inbox of charity-1', 'deny', await query(pending, 'editRequests', { ownerOrgId: 'charity-1' }));
  expect('admin lists new requests', 'allow', await query(admin, 'editRequests', { status: 'new' }));

  // ---- editRequests: decisions ----
  expect('requester approves its own request', 'deny', await commit(other, [decide('r1', 'approved', { by: 'charity-2' })]));
  expect('owner rejects without note', 'deny', await commit(owner, [decide('r1', 'rejected')]));
  expect('admin decides before 72h', 'deny', await commit(admin, [decide('r1', 'rejected', { by: 'admin-1', admin: true, note: 'مش مظبوط' })]));
  expect('owner asks for clarification', 'allow', await commit(owner, [decide('r1', 'clarification', { note: 'ابعتوا الرقم كامل' })]));
  expect('owner decides twice', 'deny', await commit(owner, [decide('r1', 'approved')]));
  expect('resubmit under the clarified parent', 'allow', await commit(other, [request('r11', { parentRequestId: 'r1' })]));
  expect('owner approves the new version', 'allow', await commit(owner, [decide('r11', 'approved')]));

  await commit(OWNER, [{ ...request('r-old'), data: { ...request('r-old').data, createdAt: old, updatedAt: old } }]);
  expect('admin asks for clarification', 'deny', await commit(admin, [decide('r-old', 'clarification', { by: 'admin-1', admin: true, note: 'وضحوا' })]));
  expect('owner claims to be admin', 'deny', await commit(owner, [decide('r-old', 'approved', { admin: true })]));
  expect('admin rejects an overdue request', 'allow', await commit(admin, [decide('r-old', 'rejected', { by: 'admin-1', admin: true, note: 'البيانات مش كافية' })]));
  expect('delete a request', 'deny', await (async () => {
    const res = await fetch(`${BASE}/editRequests/r1`, { method: 'DELETE', headers: { Authorization: `Bearer ${owner}` } });
    return res.ok ? 'allow' : `deny(${res.status})`; })());

  console.log(failed ? `${failed} FAILED` : 'ALL PASSED');
  process.exit(failed ? 1 : 0);
})();
