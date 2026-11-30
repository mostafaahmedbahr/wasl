'use strict';

// WASL trusted backend — Phase 1.
// Every mutation re-checks authority here; Firestore rules deny client writes.
// Caller identity claims required by this file:
//   globalRole: SUPER_ADMIN | DONOR | NONE
//   orgRoles: { <orgId>: 'ORG_ADMIN' | 'ORG_STAFF' | 'FIELD_RESEARCHER' }
// These claims are issued by the admin SDK, never by the client.

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

initializeApp();
const db = getFirestore();

const callableOptions = { enforceAppCheck: true };

const ALLOWED_ROLES = ['ORG_ADMIN', 'ORG_STAFF', 'FIELD_RESEARCHER'];
const ALLOWED_SCOPES = [
  'registry_viewer',
  'registry_writer',
  'identity_search',
  'aid_writer',
  'needs_manager',
  'edit_requester',
  'approval_decider',
  'reports_viewer',
];

function requireString(data, key) {
  const value = data && data[key];
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new HttpsError('invalid-argument', `${key} is required.`);
  }
  return value.trim();
}

function requireSignedIn(request) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in required.');
  }
  return request.auth;
}

function requireAdmin(request) {
  const auth = requireSignedIn(request);
  if (auth.token.globalRole !== 'SUPER_ADMIN') {
    throw new HttpsError('permission-denied', 'Platform admin only.');
  }
  return auth;
}

function requireOrgAdmin(request, orgId) {
  const auth = requireSignedIn(request);
  if (auth.token.globalRole === 'SUPER_ADMIN') return auth;
  const roles = auth.token.orgRoles || {};
  if (roles[orgId] !== 'ORG_ADMIN') {
    throw new HttpsError('permission-denied', 'Organization admin only.');
  }
  return auth;
}

async function writeAudit(auth, event, targetType, targetId, reason) {
  await db.collection('auditLogs').add({
    event,
    actorUid: auth.uid,
    actorOrgId: auth.token.orgId || null,
    targetType,
    targetId,
    reason: reason || null,
    timestamp: FieldValue.serverTimestamp(),
  });
}

exports.approveOrganization = onCall(callableOptions, async (request) => {
  const auth = requireAdmin(request);
  const orgId = requireString(request.data, 'orgId');
  const ref = db.collection('organizations').doc(orgId);

  await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);
    if (!snapshot.exists) {
      throw new HttpsError('not-found', 'Organization not found.');
    }
    if (snapshot.data().status === 'approved') return;
    tx.update(ref, {
      status: 'approved',
      approvalBy: auth.uid,
      approvedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
  });

  await writeAudit(auth, 'ORG_APPROVED', 'organization', orgId);
  return { ok: true };
});

exports.suspendOrganization = onCall(callableOptions, async (request) => {
  const auth = requireAdmin(request);
  const orgId = requireString(request.data, 'orgId');
  const reason = requireString(request.data, 'reason');
  const ref = db.collection('organizations').doc(orgId);

  await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);
    if (!snapshot.exists) {
      throw new HttpsError('not-found', 'Organization not found.');
    }
    tx.update(ref, {
      status: 'suspended',
      suspensionReason: reason,
      updatedAt: FieldValue.serverTimestamp(),
    });
  });

  await writeAudit(auth, 'ORG_SUSPENDED', 'organization', orgId, reason);
  return { ok: true };
});

exports.assignStaff = onCall(callableOptions, async (request) => {
  const data = request.data || {};
  const orgId = requireString(data, 'orgId');
  const auth = requireOrgAdmin(request, orgId);
  const uid = requireString(data, 'uid');
  const role = requireString(data, 'role');
  if (!ALLOWED_ROLES.includes(role)) {
    throw new HttpsError('invalid-argument', 'Unknown role.');
  }

  const scopes = Array.isArray(data.scopes) ? data.scopes : [];
  if (!scopes.every((scope) => typeof scope === 'string' && ALLOWED_SCOPES.includes(scope))) {
    throw new HttpsError('invalid-argument', 'Unknown scope.');
  }

  await db.collection('orgMemberships').add({
    uid,
    orgId,
    role,
    scopes,
    status: 'active',
    assignedAt: FieldValue.serverTimestamp(),
  });

  await writeAudit(auth, 'MEMBERSHIP_CHANGED', 'membership', `${orgId}:${uid}`, 'assigned');
  return { ok: true };
});

exports.revokeMembership = onCall(callableOptions, async (request) => {
  const membershipId = requireString(request.data, 'membershipId');
  const ref = db.collection('orgMemberships').doc(membershipId);
  const snapshot = await ref.get();
  if (!snapshot.exists) {
    throw new HttpsError('not-found', 'Membership not found.');
  }

  const membership = snapshot.data();
  const auth = requireOrgAdmin(request, membership.orgId);
  if (membership.status === 'revoked') return { ok: true };

  await ref.update({
    status: 'revoked',
    revokedAt: FieldValue.serverTimestamp(),
  });

  await writeAudit(
    auth,
    'MEMBERSHIP_CHANGED',
    'membership',
    `${membership.orgId}:${membership.uid}`,
    'revoked',
  );
  return { ok: true };
});
