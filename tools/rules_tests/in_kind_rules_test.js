// In-kind donation rules (docs v1.10, INK-1..11) against the Firestore
// emulator (REST, no packages). Run from the repo root:
//   firebase emulators:exec --only firestore --project wasl-test "node tools/rules_tests/in_kind_rules_test.js"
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

// filters: { field: value, ... } joined with AND; an array value is IN.
async function list(auth, filters) {
  const all = Object.entries(filters).map(([k, v]) => (
    { fieldFilter: { field: { fieldPath: k }, op: Array.isArray(v) ? 'IN' : 'EQUAL', value: val(v) } }));
  const where = all.length === 1 ? all[0] : { compositeFilter: { op: 'AND', filters: all } };
  const res = await fetch(`${BASE}:runQuery`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${auth}` },
    body: JSON.stringify({ structuredQuery: { from: [{ collectionId: 'inKindOffers' }], where } }),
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
const DAY = 24 * 3600 * 1000;

const charityUser = (status, governorate) => ({
  accountType: 'CHARITY_ORG', status: 'active', governorate, displayName: 'جمعية',
  organizationProfile: { status, nameAr: 'جمعية', addressDetails: 'شارع التحرير', contactEmail: 'khair@x.test', contactPhone: '01111111111' },
});
const staffUser = { accountType: 'CHARITY_STAFF', status: 'active', staffOrgId: 'charity-1' };
const membership = (uid, role) => ({ path: `orgMemberships/${uid}`, data: {
  uid, orgId: 'charity-1', orgName: 'الخير', role, status: 'active' } });

const offer = (extra = {}) => ({
  donorUid: 'donor-1', category: 'clothes', condition: 'good', title: 'هدوم أطفال شتوي',
  quantity: 'شنطتين', description: 'مقاسات من ٤ لـ ٨ سنين', photos: [{ url: 'https://res.cloudinary.com/x.jpg', publicId: 'x' }],
  governorate: 'cairo', area: 'nasr_city', handover: 'pickup', status: 'open',
  createdAt: SERVER, updatedAt: SERVER, ...extra,
});
const contact = (extra = {}) => ({
  donorUid: 'donor-1', donorName: 'علي حسن', phone: '01012345678', addressDetails: 'مدينة نصر', createdAt: SERVER, ...extra,
});
const create = (id, o = {}, c = {}) => [
  { path: `inKindOffers/${id}`, data: offer(o) },
  { path: `inKindOffers/${id}/private/contact`, data: contact(c) },
];
const seeded = (extra = {}) => ({ ...offer({ createdAt: new Date(), updatedAt: new Date(), ...extra }) });

// INK-12: claimCounts.<orgId> = n (this charity's nth claim on the offer).
const claim = (id, orgId, by, n = 1) => ({ path: `inKindOffers/${id}`,
  mask: ['status', 'claimedOrgId', 'claimedOrgName', 'claimedByUid', 'claimedAt', 'updatedAt', `claimCounts.\`${orgId}\``],
  data: { status: 'claimed', claimedOrgId: orgId, claimedOrgName: 'جمعية الخير', claimedByUid: by, claimedAt: SERVER, updatedAt: SERVER,
    claimCounts: { [orgId]: n } } });
// INK-10: a copy of the charity's profile (charityUser below).
const claimerOf = (id, orgId, by, extra = {}) => ({ path: `inKindOffers/${id}/private/claimer`, data: {
  orgId, orgName: 'جمعية الخير', nameEn: '', about: '', phone: '01111111111', contactName: 'أحمد',
  addressDetails: 'شارع التحرير', contactEmail: 'khair@x.test', websiteUrl: '', governorate: 'cairo', area: '',
  claimedByUid: by, createdAt: SERVER, ...extra } });
// INK-10: a claim writes the offer and private/claimer together.
const claiming = (id, orgId, by, extra = {}, n = 1) => [claim(id, orgId, by, n), claimerOf(id, orgId, by, extra)];
const release = (id) => ({ path: `inKindOffers/${id}`,
  mask: ['status', 'claimedOrgId', 'claimedOrgName', 'claimedByUid', 'claimedAt', 'updatedAt'],
  data: { status: 'open', updatedAt: SERVER } });
const receive = (id, by) => ({ path: `inKindOffers/${id}`, mask: ['status', 'receivedByUid', 'receivedAt', 'updatedAt'],
  data: { status: 'received', receivedByUid: by, receivedAt: SERVER, updatedAt: SERVER } });
const cancel = (id) => ({ path: `inKindOffers/${id}`, mask: ['status', 'cancelledAt', 'updatedAt'],
  data: { status: 'cancelled', cancelledAt: SERVER, updatedAt: SERVER } });

(async () => {
  const claimedBy1 = { status: 'claimed', claimedOrgId: 'charity-1', claimedOrgName: 'الخير', claimedByUid: 'charity-1', claimedAt: new Date() };
  const lapsedBy1 = { ...claimedBy1, claimedAt: new Date(Date.now() - 8 * DAY), claimCounts: { 'charity-1': 1 } };
  const seededClaimer = (orgId) => ({ ...claimerOf('x', orgId, orgId).data, orgName: 'الخير', createdAt: new Date() });
  await commit(OWNER, [
    { path: 'users/donor-1', data: { accountType: 'DONOR', status: 'active', governorate: 'cairo' } },
    { path: 'users/donor-2', data: { accountType: 'DONOR', status: 'active', governorate: 'cairo' } },
    { path: 'users/charity-1', data: charityUser('approved', 'cairo') },
    { path: 'users/charity-2', data: charityUser('approved', 'giza') },
    { path: 'users/charity-3', data: charityUser('pending', 'cairo') },
    { path: 'users/charity-4', data: charityUser('approved', 'cairo') },
    { path: 'users/aid-officer', data: staffUser },
    { path: 'users/viewer', data: staffUser },
    membership('aid-officer', 'AID_OFFICER'),
    membership('viewer', 'VIEWER'),
    { path: 'inKindOffers/o-open', data: seeded() },
    { path: 'inKindOffers/o-open/private/contact', data: contact({ createdAt: new Date() }) },
    { path: 'inKindOffers/o-open2', data: seeded() },
    { path: 'inKindOffers/o-open3', data: seeded() },
    { path: 'inKindOffers/o-expired', data: seeded({ expiresAt: new Date(Date.now() - DAY) }) },
    { path: 'inKindOffers/o-claimed', data: seeded({ ...claimedBy1, claimCounts: { 'charity-1': 1 } }) },
    { path: 'inKindOffers/o-claimed/private/contact', data: contact({ createdAt: new Date() }) },
    { path: 'inKindOffers/o-claimed/private/claimer', data: seededClaimer('charity-1') },
    { path: 'inKindOffers/o-received', data: seeded({ ...claimedBy1, status: 'received' }) },
    { path: 'inKindOffers/o-lapsed', data: seeded(lapsedBy1) },
    { path: 'inKindOffers/o-lapsed/private/contact', data: contact({ createdAt: new Date() }) },
    { path: 'inKindOffers/o-lapsed/private/claimer', data: seededClaimer('charity-1') },
    { path: 'inKindOffers/o-lapsed2', data: seeded(lapsedBy1) },
    { path: 'inKindOffers/o-relapse', data: seeded(lapsedBy1) },
    { path: 'inKindOffers/o-used', data: seeded({ ...lapsedBy1, claimCounts: { 'charity-1': 2 } }) },
  ]);

  const donor = token('donor-1'), donor2 = token('donor-2');
  const c1 = token('charity-1'), giza = token('charity-2'), pending = token('charity-3'), c4 = token('charity-4');
  const aid = token('aid-officer'), viewer = token('viewer');

  // INK-1/2: creating.
  expect('donor creates offer + contact', 'allow', await commit(donor, create('n1')));
  expect('offer without its contact', 'deny', await commit(donor, [create('n2')[0]]));
  expect('contact alone for an existing offer', 'deny', await commit(donor, [{ path: 'inKindOffers/o-open2/private/contact', data: contact() }]));
  expect('charity creates an offer', 'deny', await commit(c1, create('n3', { donorUid: 'charity-1' }, { donorUid: 'charity-1' })));
  expect('offer in another donor\'s name', 'deny', await commit(donor, create('n4', { donorUid: 'donor-2' })));
  expect('unknown category', 'deny', await commit(donor, create('n5', { category: 'cars' })));
  expect('five photos', 'deny', await commit(donor, create('n6', { photos: [1, 2, 3, 4, 5].map((i) => ({ url: `u${i}`, publicId: `p${i}` })) })));
  expect('starts claimed', 'deny', await commit(donor, create('n7', { status: 'claimed' })));
  expect('an older app still sends expiresAt', 'allow', await commit(donor, create('n8', { expiresAt: new Date(Date.now() + 30 * DAY) })));
  expect('extra field (phone on the offer)', 'deny', await commit(donor, create('n9', { phone: '01012345678' })));
  expect('contact with a bad phone', 'deny', await commit(donor, create('n10', {}, { phone: '12345' })));
  expect('raw national id on the offer', 'deny', await commit(donor, create('n11', { nationalId: '29001011234567' })));

  // INK-3: who reads what.
  expect('approved charity lists open offers in its governorate', 'allow', await list(c1, { governorate: 'cairo', status: 'open' }));
  expect('staff viewer lists them too', 'allow', await list(viewer, { governorate: 'cairo', status: 'open' }));
  expect('charity in another governorate', 'deny', await list(giza, { governorate: 'cairo', status: 'open' }));
  expect('pending charity', 'deny', await list(pending, { governorate: 'cairo', status: 'open' }));
  expect('a donor lists the governorate', 'deny', await list(donor2, { governorate: 'cairo', status: 'open' }));
  expect('donor lists own offers', 'allow', await list(donor, { donorUid: 'donor-1' }));
  expect('donor lists another donor', 'deny', await list(donor2, { donorUid: 'donor-1' }));
  expect('charity lists its claims', 'allow', await list(c1, { claimedOrgId: 'charity-1' }));
  expect('charity lists another charity\'s claims', 'deny', await list(c4, { claimedOrgId: 'charity-1' }));
  expect('charity reads one claimed offer of its governorate', 'allow', await getDoc(c4, 'inKindOffers/o-claimed'));

  // INK-2: contact.
  expect('donor reads own contact', 'allow', await getDoc(donor, 'inKindOffers/o-open/private/contact'));
  expect('charity reads contact of an open offer', 'deny', await getDoc(c1, 'inKindOffers/o-open/private/contact'));
  expect('claiming charity reads contact', 'allow', await getDoc(c1, 'inKindOffers/o-claimed/private/contact'));
  expect('its aid officer reads contact', 'allow', await getDoc(aid, 'inKindOffers/o-claimed/private/contact'));
  expect('other charity reads contact', 'deny', await getDoc(c4, 'inKindOffers/o-claimed/private/contact'));
  expect('another donor reads contact', 'deny', await getDoc(donor2, 'inKindOffers/o-claimed/private/contact'));
  expect('contact is never changed', 'deny', await commit(donor, [{ path: 'inKindOffers/o-open/private/contact', mask: ['phone'], data: { phone: '01099999999' } }]));

  // INK-10: the claiming charity, for the donor.
  expect('donor reads the claimer of a claimed offer', 'allow', await getDoc(donor, 'inKindOffers/o-claimed/private/claimer'));
  expect('another donor reads the claimer', 'deny', await getDoc(donor2, 'inKindOffers/o-claimed/private/claimer'));
  expect('the claiming charity reads its claimer', 'allow', await getDoc(c1, 'inKindOffers/o-claimed/private/claimer'));
  expect('another charity reads the claimer', 'deny', await getDoc(c4, 'inKindOffers/o-claimed/private/claimer'));
  expect('claimer written without a claim', 'deny', await commit(c1, [claimerOf('o-claimed', 'charity-1', 'charity-1')]));
  expect('claim without its claimer', 'deny', await commit(c1, [claim('o-open', 'charity-1', 'charity-1')]));
  expect('claimer with a bad phone', 'deny', await commit(c1, claiming('o-open', 'charity-1', 'charity-1', { phone: '123' })));
  expect('claimer with a phone not on the profile', 'deny', await commit(c1, claiming('o-open', 'charity-1', 'charity-1', { phone: '01222222222' })));
  expect('claimer naming another charity', 'deny', await commit(c1, [claim('o-open', 'charity-1', 'charity-1'), claimerOf('o-open', 'charity-4', 'charity-1')]));
  expect('claimer with an extra field', 'deny', await commit(c1, claiming('o-open', 'charity-1', 'charity-1', { bankAccountNumber: '123' })));
  expect('claimer with an address not on the profile', 'deny', await commit(c1, claiming('o-open', 'charity-1', 'charity-1', { addressDetails: 'عنوان تاني' })));
  expect('claimer with an email not on the profile', 'deny', await commit(c1, claiming('o-open', 'charity-1', 'charity-1', { contactEmail: 'x@y.z' })));

  // INK-4: claiming.
  expect('charity in another governorate claims', 'deny', await commit(giza, claiming('o-open', 'charity-2', 'charity-2')));
  expect('pending charity claims', 'deny', await commit(pending, claiming('o-open', 'charity-3', 'charity-3')));
  expect('staff viewer claims', 'deny', await commit(viewer, claiming('o-open', 'charity-1', 'viewer')));
  expect('claim for another charity', 'deny', await commit(c4, claiming('o-open', 'charity-1', 'charity-4')));
  expect('an offer past its old expiresAt can still be claimed', 'allow', await commit(c1, claiming('o-expired', 'charity-1', 'charity-1')));
  expect('claim that counts as the second at once', 'deny', await commit(c4, claiming('o-open', 'charity-4', 'charity-4', {}, 2)));
  expect('claim that changes another charity\'s count', 'deny', await commit(c4, [{ ...claim('o-open', 'charity-4', 'charity-4'),
    mask: [...claim('o-open', 'charity-4', 'charity-4').mask, 'claimCounts.`charity-1`'],
    data: { ...claim('o-open', 'charity-4', 'charity-4').data, claimCounts: { 'charity-4': 1, 'charity-1': 0 } } },
    claimerOf('o-open', 'charity-4', 'charity-4')]));
  expect('claim an already claimed offer', 'deny', await commit(c4, claiming('o-claimed', 'charity-4', 'charity-4')));
  expect('claim and edit the title', 'deny', await commit(c1, [{ ...claim('o-open', 'charity-1', 'charity-1'),
    mask: [...claim('o-open', 'charity-1', 'charity-1').mask, 'title'], data: { ...claim('o-open', 'charity-1', 'charity-1').data, title: 'تغيير' } },
    claimerOf('o-open', 'charity-1', 'charity-1')]));
  expect('aid officer claims for its charity', 'allow', await commit(aid, claiming('o-open', 'charity-1', 'aid-officer')));
  expect('second charity claims the same offer', 'deny', await commit(c4, claiming('o-open', 'charity-4', 'charity-4')));

  // INK-11: a claim not received within 7 days opens again.
  expect('lists open and claimed of its governorate', 'allow', await list(c4, { governorate: 'cairo', status: ['open', 'claimed'] }));
  expect('lists received of its governorate', 'deny', await list(c4, { governorate: 'cairo', status: ['claimed', 'received'] }));
  expect('a donor lists claimed of the governorate', 'deny', await list(donor2, { governorate: 'cairo', status: ['open', 'claimed'] }));
  expect('claim another charity\'s claim within the week', 'deny', await commit(c4, claiming('o-claimed', 'charity-4', 'charity-4')));
  expect('the lapsed claimer claims it a second time', 'allow', await commit(c1, claiming('o-relapse', 'charity-1', 'charity-1', {}, 2)));
  expect('a charity claims a third time', 'deny', await commit(c1, claiming('o-used', 'charity-1', 'charity-1', {}, 3)));
  expect('another charity claims it after the two', 'allow', await commit(c4, claiming('o-used', 'charity-4', 'charity-4')));
  expect('lapsed claimer still marks it received', 'allow', await commit(c1, [receive('o-lapsed2', 'charity-1')]));
  expect('another charity claims a lapsed claim', 'allow', await commit(c4, claiming('o-lapsed', 'charity-4', 'charity-4')));
  expect('donor reads the new claimer', 'allow', await getDoc(donor, 'inKindOffers/o-lapsed/private/claimer'));
  expect('old claimer reads the new claimer', 'deny', await getDoc(c1, 'inKindOffers/o-lapsed/private/claimer'));
  expect('old claimer reads the contact', 'deny', await getDoc(c1, 'inKindOffers/o-lapsed/private/contact'));
  expect('new claimer reads the contact', 'allow', await getDoc(c4, 'inKindOffers/o-lapsed/private/contact'));
  expect('old claimer marks it received', 'deny', await commit(c1, [receive('o-lapsed', 'charity-1')]));
  expect('a claim within the new week', 'deny', await commit(aid, claiming('o-lapsed', 'charity-1', 'aid-officer', {}, 2)));

  // INK-5: receiving and releasing.
  expect('other charity marks received', 'deny', await commit(c4, [receive('o-claimed', 'charity-4')]));
  expect('staff viewer marks received', 'deny', await commit(viewer, [receive('o-claimed', 'viewer')]));
  expect('other charity releases the claim', 'deny', await commit(c4, [release('o-claimed')]));
  expect('release that keeps the claimer', 'deny', await commit(c1, [{ ...release('o-claimed'), mask: ['status', 'updatedAt'] }]));
  expect('release that resets the claim count', 'deny', await commit(c1, [{ ...release('o-claimed'), mask: [...release('o-claimed').mask, 'claimCounts'] }]));
  expect('claiming charity releases', 'allow', await commit(c1, [release('o-claimed')]));
  expect('after release: contact closed to it', 'deny', await getDoc(c1, 'inKindOffers/o-claimed/private/contact'));
  expect('another charity claims the released offer', 'allow', await commit(c4, claiming('o-claimed', 'charity-4', 'charity-4')));
  expect('it marks it received', 'allow', await commit(c4, [receive('o-claimed', 'charity-4')]));
  expect('received is final (release)', 'deny', await commit(c4, [release('o-claimed')]));

  // INK-6: the donor withdraws.
  expect('donor cancels a received offer', 'deny', await commit(donor, [cancel('o-received')]));
  expect('another donor cancels', 'deny', await commit(donor2, [cancel('o-open2')]));
  expect('donor edits the title', 'deny', await commit(donor, [{ path: 'inKindOffers/o-open2', mask: ['title', 'updatedAt'], data: { title: 'عنوان جديد', updatedAt: SERVER } }]));
  expect('charity cancels the donor\'s offer', 'deny', await commit(c1, [cancel('o-open2')]));
  expect('donor cancels an open offer', 'allow', await commit(donor, [cancel('o-open2')]));
  expect('donor cancels a claimed offer', 'allow', await commit(donor, [cancel('o-open')]));
  expect('claim a cancelled offer', 'deny', await commit(c1, claiming('o-open2', 'charity-1', 'charity-1')));

  // v1.12: the charity sets its public contact phone.
  const profilePhone = (phone) => [{ path: 'users/charity-4', mask: ['organizationProfile.contactPhone'],
    data: { organizationProfile: { contactPhone: phone } } }];
  expect('charity sets its contact phone', 'allow', await commit(c4, profilePhone('01099999999')));
  expect('charity clears its contact phone', 'allow', await commit(c4, profilePhone('')));
  expect('charity sets a bad contact phone', 'deny', await commit(c4, profilePhone('12345')));
  expect('a claim without a contact phone on the profile', 'deny', await commit(c4, claiming('o-open3', 'charity-4', 'charity-4', { phone: '' })));

  console.log(failed ? `\n${failed} FAILED` : '\nALL PASSED');
  process.exit(failed ? 1 : 0);
})();
