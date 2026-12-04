import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/donate/data/models/donation_draft.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donations/data/models/donation.dart';

/// Uploads the receipt to Cloudinary, then writes `donations/{id}` and
/// `donationProofs/{sha256}` in one batch. The rules refuse a reused
/// fingerprint, a case that is not published, and any status but
/// `pending_review`; the checks here only make the message precise and
/// avoid uploading an image that would be refused.
class FirebaseDonateRepository implements DonateRepository {
  const FirebaseDonateRepository(this._auth, this._firestore, this._uploader);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final ImageUploader _uploader;

  @override
  Future<String> submit(DonationDraft draft) async {
    final user = _auth.currentUser;
    if (user == null) throw const DonationFailure('not_signed_in');
    final sha = sha256.convert(draft.receiptBytes).toString();
    final caseId = draft.publicCase.id;

    try {
      final proof = await _firestore
          .collection('donationProofs')
          .doc(sha)
          .get();
      if (proof.exists) throw const DonationFailure('receipt_used');
      final live = await _firestore.collection('publicCases').doc(caseId).get();
      if (live.data()?['status'] != PublicCaseStatus.published.backendValue) {
        throw const DonationFailure('case_not_accepting');
      }
    } on FirebaseException catch (error) {
      _log('check', error);
      throw const DonationFailure('donation_submit_failed');
    }

    final CloudinaryUpload upload;
    try {
      upload = await _uploader.uploadImage(draft.receipt);
    } on ImageUploadFailure catch (failure) {
      throw DonationFailure(failure.code);
    }

    final donationRef = _firestore.collection('donations').doc();
    final note = draft.note.trim();
    try {
      await (_firestore.batch()
            ..set(donationRef, <String, dynamic>{
              'donorUid': user.uid,
              'donorName': draft.donorName.trim(),
              'caseId': caseId,
              'caseTitle': draft.publicCase.title,
              'orgId': draft.publicCase.ownerOrgId,
              'amount': draft.amount,
              'currency': 'EGP',
              'status': DonationStatus.pendingReview.backendValue,
              'proofUrl': upload.url,
              'proofPublicId': upload.publicId,
              'proofSha256': sha,
              if (note.isNotEmpty) 'note': note,
              'createdAt': FieldValue.serverTimestamp(),
            })
            ..set(
              _firestore.collection('donationProofs').doc(sha),
              <String, dynamic>{
                'donationId': donationRef.id,
                'donorUid': user.uid,
                'createdAt': FieldValue.serverTimestamp(),
              },
            ))
          .commit();
      return donationRef.id;
    } on FirebaseException catch (error) {
      _log('submit', error);
      throw DonationFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'donation_submit_failed',
      );
    }
  }

  static void _log(String operation, FirebaseException error) {
    if (kDebugMode) {
      debugPrint('donate.$operation: ${error.code} ${error.message}');
    }
  }
}
