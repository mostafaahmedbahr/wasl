// Staff accounts + orgMemberships + per-role permissions (docs v1.9) against
// the Firestore emulator (REST, no packages). Run from the repo root:
//   firebase emulators:exec --only firestore --project wasl-test "node tools/rules_tests/staff_rules_test.js"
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
  return res.ok ? 'allow' : `deny(${res.status})`;
}


async function list(auth, collection, filters) {
  const where = filters.length === 1
    ? { fieldFilter: { field: { fieldPath: filters[0][0] }, op: 'EQUAL', value: val(filters[0][1]) } }
    : { compositeFilter: { op: 'AND', filters: filters.map(([f, v]) => ({
        fieldFilter: { field: { fieldPath: f }, op: 'EQUAL', value: val(v) } })) } };
  const res = await fetch(`${BASE}:runQuery`, { method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredQuery: { from: [{ collectionId: collection }], where } }) });
  return res.ok ? 'allow' : `deny(${res.status})`;
}

let failed = 0;
function expect(name, want, got) {
  const ok = got.startsWith(want);
  if (!ok) failed++;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}: ${got}`);
}

const OWNER = 'owner';
const org = token('org-1'), org2 = token('org-2');
const clerk = token('clerk'), reviewer = token('reviewer'), staffAdmin = token('staff-admin');
const aidOfficer = token('aid'), viewer = token('viewer'), revoked = token('revoked');
const outsider = token('outsider'), stranger = token('stranger'), donor = token('donor-1');
const created = new Date('2026-12-01T10:00:00Z');
const firstEntry = { from: null, to: 'new', byUid: 'org-1', byName: 'الخير', at: created, reason: null };

const staffProfile = (uid, orgId = 'org-1', extra = {}) => ({ path: `users/${uid}`, data: {
  email: `${uid}@x.test`, displayName: 'موظف تجربة', accountType: 'CHARITY_STAFF', status: 'active',
  staffOrgId: orgId, passwordTemporary: true, createdAt: created, ...extra } });

const membership = (uid, role, extra = {}) => ({ path: `orgMemberships/${uid}`, data: {
  uid, orgId: 'org-1', orgName: 'الخير', role, status: 'active', displayName: 'موظف', email: `${uid}@x.test`,
  assignedByUid: 'org-1', assignedAt: SERVER, updatedAt: SERVER, ...extra } });

function household(id, status = 'new', history = [firstEntry], extra = {}) {
  return { path: `households/${id}`, data: {
    caseCode: 'CASE-1', ownerOrgId: 'org-1', status, fullName: 'محمود',
    nationalIdHash: 'a'.repeat(64), nationalIdLast4: '1234', primaryPhone: '+201012345678',
    address: { governorate: 'cairo', area: 'nasr_city', details: '', housingType: 'rented', rentAmount: 1500 },
    family: { size: 4, members: [] }, assessment: { classification: 'poor' },
    needs: [], previousAid: { received: false }, statusHistory: history,
    createdByUid: 'org-1', createdAt: created, updatedAt: created, version: 1, ...extra,
  } };
}

function step(id, from, to, by, { reason = null, version = 2 } = {}) {
  const entry = { from, to, byUid: by, byName: 'موظف', at: new Date(), reason };
  return { path: `households/${id}`, mask: ['status', 'statusHistory', 'updatedAt', 'updatedByUid', 'version'],
    data: { status: to, statusHistory: [firstEntry, entry], updatedAt: SERVER, updatedByUid: by, version } };
}

function newCase(id, by) {
  const h = household(id);
  return { ...h, data: { ...h.data, createdByUid: by, status: 'new' } };
}

function aid(id, by) {
  return { path: `aidRecords/${id}`, data: {
    caseId: 'h-appr', orgId: 'org-1', type: 'food', quantity: 1, value: 500,
    date: new Date(), deliveredByUid: by, deliveredByName: 'موظف',
    deliveryMethod: 'in_person', proofUrl: null, proofPublicId: null, notes: null,
    supersedes: null, createdAt: SERVER,
  } };
}

function publicCase(id, extra = {}) {
  return {
    ownerOrgId: 'org-1', orgName: 'الخير', orgLogoUrl: null, title: 'أسرة تحتاج إيجار',
    story: 'أسرة من خمسة أفراد متأخرة في سداد الإيجار منذ شهرين.', category: 'housing',
    governorate: 'cairo', area: 'nasr_city', requiredAmount: 3000,
    payment: { bankName: '', bankAccountNumber: '', note: 'إنستاباي' }, status: 'published',
    publishedByUid: 'org-1', publishedAt: created, updatedAt: created, ...extra,
  };
}

const reject = (id, by) => ({ path: `donations/${id}`, mask: ['status', 'reviewedByUid', 'reviewedAt', 'rejectReason'],
  data: { status: 'rejected', reviewedByUid: by, reviewedAt: SERVER, rejectReason: 'الإيصال مش واضح' } });

(async () => {
  const charity = (uid, extra = {}) => ({ path: `users/${uid}`, data: { accountType: 'CHARITY_ORG', status: 'active',
    organizationProfile: { status: 'approved', nameAr: 'الخير' }, ...extra } });
  await commit(OWNER, [
    charity('org-1'), charity('org-2'),
    charity('org-susp', { status: 'suspended' }),
    { path: 'users/donor-1', data: { accountType: 'DONOR', status: 'active', email: 'donor-1@x.test' } },
    staffProfile('reviewer'), staffProfile('staff-admin'), staffProfile('aid'), staffProfile('viewer'),
    staffProfile('revoked'), staffProfile('outsider', 'org-susp'), staffProfile('stranger', 'org-2'),
    household('h-new'), household('h-rev', 'under_review'), household('h-acc', 'accepted'),
    household('h-acc2', 'accepted'), household('h-appr', 'approved'), household('h-appr3', 'approved'),
    household('h-pub', 'approved'),
    { path: 'publicCases/h-appr3', data: publicCase('h-appr3') },
    household('h-o2', 'new', [firstEntry], { ownerOrgId: 'org-2', caseCode: 'CASE-00077', nationalIdHash: 'c'.repeat(64), createdByUid: 'org-2' }),
    { path: `identityLookup/${'c'.repeat(64)}`, data: { owners: { 'h-o2': { ownerOrgId: 'org-2', caseCode: 'CASE-00077' } },
      lastHouseholdId: 'h-o2', updatedAt: created } },
    { path: 'donations/d3', data: { donorUid: 'donor-1', orgId: 'org-1', caseId: 'h-appr3', amount: 250,
      currency: 'EGP', status: 'pending_review', createdAt: created } },
    { path: 'donations/d1', data: { donorUid: 'donor-1', orgId: 'org-1', caseId: 'h-appr', amount: 100,
      currency: 'EGP', status: 'pending_review', createdAt: created } },
    { path: 'donations/d2', data: { donorUid: 'donor-1', orgId: 'org-1', caseId: 'h-appr', amount: 100,
      currency: 'EGP', status: 'pending_review', createdAt: created } },
  ]);
  await commit(OWNER, [
    membership('reviewer', 'CASE_REVIEWER'), membership('staff-admin', 'ORG_ADMIN'),
    membership('aid', 'AID_OFFICER'), membership('viewer', 'VIEWER'),
    membership('revoked', 'REGISTRATION_CLERK', { status: 'revoked' }),
    { ...membership('outsider', 'ORG_ADMIN'), data: { ...membership('outsider', 'ORG_ADMIN').data, orgId: 'org-susp' } },
  ]);

  // ---- Staff profile (created by the new account itself) ----
  expect('new staff writes its profile', 'allow', await commit(clerk, [staffProfile('clerk')]));
  expect('donor profile with staffOrgId', 'deny', await commit(token('d2'), [{ path: 'users/d2', data: {
    email: 'd2@x.test', displayName: 'x', accountType: 'DONOR', status: 'active', staffOrgId: 'org-1' } }]));
  expect('staff profile without temporary password', 'deny', await commit(token('s3'), [staffProfile('s3', 'org-1', { passwordTemporary: false })]));
  expect('staff profile with a role field', 'deny', await commit(token('s4'), [staffProfile('s4', 'org-1', { orgRole: 'ORG_ADMIN' })]));

  // ---- Memberships ----
  expect('charity adds its new staff', 'allow', await commit(org, [membership('clerk', 'REGISTRATION_CLERK')]));
  expect('charity adds staff made for another charity', 'deny', await commit(org, [membership('stranger', 'VIEWER')]));
  expect('charity adds a donor as staff', 'deny', await commit(org, [membership('donor-1', 'VIEWER')]));
  expect('membership with an unknown role', 'deny', await commit(org, [{ ...membership('stranger', 'BOSS'), data: { ...membership('stranger', 'BOSS').data, orgId: 'org-2' } }]));
  expect('other charity adds staff to org-1', 'deny', await commit(org2, [{ ...membership('stranger', 'VIEWER'), data: { ...membership('stranger', 'VIEWER').data, assignedByUid: 'org-2' } }]));
  expect('clerk changes a role', 'deny', await commit(clerk, [{ path: 'orgMemberships/viewer', mask: ['role', 'updatedAt', 'updatedByUid'],
    data: { role: 'ORG_ADMIN', updatedAt: SERVER, updatedByUid: 'clerk' } }]));
  expect('staff admin changes a role', 'allow', await commit(staffAdmin, [{ path: 'orgMemberships/viewer', mask: ['role', 'updatedAt', 'updatedByUid'],
    data: { role: 'VIEWER', updatedAt: SERVER, updatedByUid: 'staff-admin' } }]));
  expect('staff admin edits its own membership', 'deny', await commit(staffAdmin, [{ path: 'orgMemberships/staff-admin', mask: ['status', 'updatedAt', 'updatedByUid'],
    data: { status: 'revoked', updatedAt: SERVER, updatedByUid: 'staff-admin' } }]));
  expect('charity lists its members', 'allow', await (async () => {
    const res = await fetch(`${BASE}:runQuery`, { method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${org}` },
      body: JSON.stringify({ structuredQuery: { from: [{ collectionId: 'orgMemberships' }],
        where: { fieldFilter: { field: { fieldPath: 'orgId' }, op: 'EQUAL', value: val('org-1') } } } }) });
    return res.ok ? 'allow' : `deny(${res.status})`; })());
  expect('staff reads its own membership', 'allow', await getDoc(viewer, 'orgMemberships/viewer'));
  expect('staff reads its charity profile', 'allow', await getDoc(viewer, 'users/org-1'));
  expect('staff reads another charity profile', 'deny', await getDoc(viewer, 'users/org-2'));
  expect('viewer reads another membership', 'deny', await getDoc(viewer, 'orgMemberships/aid'));

  // ---- What each role may do ----
  expect('clerk reads a case', 'allow', await getDoc(clerk, 'households/h-new'));
  expect('viewer reads a case', 'allow', await getDoc(viewer, 'households/h-new'));
  expect('revoked staff reads a case', 'deny', await getDoc(revoked, 'households/h-new'));
  expect('staff of a suspended charity reads', 'deny', await getDoc(outsider, 'households/h-new'));
  expect('staff of org-2 reads org-1 case', 'deny', await getDoc(stranger, 'households/h-new'));
  expect('clerk registers a case', 'allow', await commit(clerk, [newCase('h-clerk', 'clerk')]));
  expect('viewer registers a case', 'deny', await commit(viewer, [newCase('h-viewer', 'viewer')]));
  expect('clerk submits new → under_review', 'allow', await commit(clerk, [step('h-new', 'new', 'under_review', 'clerk')]));
  expect('clerk accepts a case', 'deny', await commit(clerk, [step('h-rev', 'under_review', 'accepted', 'clerk')]));
  expect('reviewer accepts a case', 'allow', await commit(reviewer, [step('h-rev', 'under_review', 'accepted', 'reviewer')]));
  expect('reviewer gives final approval', 'deny', await commit(reviewer, [step('h-acc', 'accepted', 'approved', 'reviewer')]));
  expect('staff admin gives final approval', 'allow', await commit(staffAdmin, [step('h-acc', 'accepted', 'approved', 'staff-admin')]));
  expect('aid officer archives', 'deny', await commit(aidOfficer, [step('h-acc2', 'accepted', 'rejected', 'aid', { reason: 'مكررة' })]));
  expect('aid officer records aid', 'allow', await commit(aidOfficer, [aid('a1', 'aid')]));
  expect('clerk records aid', 'deny', await commit(clerk, [aid('a2', 'clerk')]));
  expect('aid officer marks delivered', 'allow', await commit(aidOfficer, [step('h-appr', 'approved', 'completed', 'aid')]));
  expect('viewer rejects a donation', 'deny', await commit(viewer, [reject('d1', 'viewer')]));
  expect('aid officer rejects a donation', 'allow', await commit(aidOfficer, [reject('d2', 'aid')]));

  // ---- Heavy writes stay under the Rules expression limit ----
  expect('aid officer completes + closes the public copy', 'allow', await commit(aidOfficer, [
    step('h-appr3', 'approved', 'completed', 'aid'),
    { path: 'publicCases/h-appr3', mask: ['status', 'closedReason', 'updatedAt'],
      data: { status: 'closed', closedReason: 'completed', updatedAt: SERVER } }]));
  expect('aid officer confirms a donation + funding', 'allow', await commit(aidOfficer, [
    { path: 'donations/d3', mask: ['status', 'reviewedByUid', 'reviewedAt'],
      data: { status: 'confirmed', reviewedByUid: 'aid', reviewedAt: SERVER } },
    { path: 'caseFunding/h-appr3', data: { orgId: 'org-1', collectedAmount: 250, confirmedCount: 1,
      lastDonationId: 'd3', updatedAt: SERVER } }]));
  const publish = (by) => ({ path: 'publicCases/h-pub', data: { ...publicCase('h-pub'),
    publishedByUid: by, publishedAt: SERVER, updatedAt: SERVER } });
  expect('reviewer publishes a case', 'deny', await commit(reviewer, [publish('reviewer')]));
  expect('staff admin publishes a case', 'allow', await commit(staffAdmin, [publish('staff-admin')]));

  const editRequest = (id, by) => ({ path: `editRequests/${id}`, data: {
    householdId: 'h-o2', caseCode: 'CASE-00077', nationalIdHash: 'c'.repeat(64), ownerOrgId: 'org-2',
    requesterOrgId: 'org-1', requesterOrgName: 'الخير', requesterUid: by,
    note: 'رقم التليفون اتغير للرقم الجديد', reason: 'الأسرة بلغتنا', status: 'new',
    parentRequestId: null, createdAt: SERVER, updatedAt: SERVER } });
  expect('viewer sends an edit request', 'deny', await commit(viewer, [editRequest('e1', 'viewer')]));
  expect('staff admin sends an edit request', 'allow', await commit(staffAdmin, [editRequest('e2', 'staff-admin')]));

  // ---- Activity log + edit-request alerts (docs v1.9) ----
  expect('staff admin lists aid records', 'allow', await list(staffAdmin, 'aidRecords', [['orgId', 'org-1']]));
  expect('staff admin lists confirmed donations', 'allow', await list(staffAdmin, 'donations', [['orgId', 'org-1'], ['status', 'confirmed']]));
  expect('staff admin lists incoming edit requests', 'allow', await list(staffAdmin, 'editRequests', [['ownerOrgId', 'org-1'], ['status', 'new']]));
  expect('clerk lists sent edit requests', 'allow', await list(clerk, 'editRequests', [['requesterOrgId', 'org-1']]));
  expect('staff admin lists the staff', 'allow', await list(staffAdmin, 'orgMemberships', [['orgId', 'org-1']]));
  expect('viewer lists the staff', 'deny', await list(viewer, 'orgMemberships', [['orgId', 'org-1']]));
  expect('suspended charity staff lists aid', 'deny', await list(outsider, 'aidRecords', [['orgId', 'org-susp']]));

  // ---- Temporary password ----
  expect('staff clears its temporary password', 'allow', await commit(viewer, [{ path: 'users/viewer', mask: ['passwordTemporary', 'updatedAt'],
    data: { passwordTemporary: false, updatedAt: SERVER } }]));
  expect('staff changes its charity', 'deny', await commit(viewer, [{ path: 'users/viewer', mask: ['staffOrgId', 'updatedAt'],
    data: { staffOrgId: 'org-2', updatedAt: SERVER } }]));

  // ---- Revoking ----
  expect('charity revokes a member', 'allow', await commit(org, [{ path: 'orgMemberships/clerk', mask: ['status', 'updatedAt', 'updatedByUid'],
    data: { status: 'revoked', updatedAt: SERVER, updatedByUid: 'org-1' } }]));
  expect('revoked clerk registers a case', 'deny', await commit(clerk, [newCase('h-clerk2', 'clerk')]));

  console.log(failed ? `${failed} FAILED` : 'ALL PASSED');
  process.exit(failed ? 1 : 0);
})();
