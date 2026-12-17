import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';

/// The charity the signed-in user acts for, as in-kind donations need it:
/// its id, the name donors see on a claim, and the governorate whose offers
/// it sees (INK-3), and what the donor sees of it on a claim (INK-10).
@immutable
class InKindOrg {
  const InKindOrg({
    required this.id,
    required this.name,
    required this.governorate,
    required this.isApproved,
    this.nameEn = '',
    this.about = '',
    this.addressDetails = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.websiteUrl = '',
    this.area = '',
    this.coordinates,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String governorate;
  final bool isApproved;
  final String nameEn;
  final String about;
  final String addressDetails;
  final String contactEmail;

  /// The public number on the profile (INK-10); empty when not set.
  final String contactPhone;
  final String websiteUrl;
  final String area;

  /// `{lat, lng}` as on the profile.
  final Map<String, double>? coordinates;
  final String? logoUrl;
}

/// Reads [InKindOrg] from `users/{orgId}` (the rules check the same
/// document). Staff read their charity's profile, which the rules allow.
class InKindOrgResolver {
  const InKindOrgResolver(this._auth, this._firestore, this._orgResolver);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;

  /// Throws [InKindFailure]: `not_signed_in`, `no_governorate`,
  /// `in_kind_load_failed`, or the resolver's organization codes.
  Future<InKindOrg> current() async {
    final user = _auth.currentUser;
    if (user == null) throw const InKindFailure('not_signed_in');
    final String orgId;
    try {
      orgId = await _orgResolver.ownerOrgIdOf(user);
    } on CaseFailure catch (failure) {
      throw InKindFailure(failure.code);
    }
    final Map<String, dynamic>? data;
    try {
      data = (await _firestore.collection('users').doc(orgId).get()).data();
    } on FirebaseException {
      throw const InKindFailure('in_kind_load_failed');
    }
    final profile = data?['organizationProfile'];
    final governorate = data?['governorate'];
    if (governorate is! String || governorate.isEmpty) {
      throw const InKindFailure('no_governorate');
    }
    String? text(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;
    String raw(Object? value) => value is String ? value : '';
    return InKindOrg(
      id: orgId,
      name:
          text(profile is Map ? profile['nameAr'] : null) ??
          text(profile is Map ? profile['nameEn'] : null) ??
          text(data?['displayName']) ??
          '',
      governorate: governorate,
      isApproved: profile is Map && profile['status'] == 'approved',
      // Copied as stored: the rules compare the claim's copy with the
      // account field by field (INK-10).
      nameEn: raw(profile is Map ? profile['nameEn'] : null),
      about: raw(profile is Map ? profile['about'] : null),
      addressDetails: raw(profile is Map ? profile['addressDetails'] : null),
      contactEmail: raw(profile is Map ? profile['contactEmail'] : null),
      contactPhone: raw(profile is Map ? profile['contactPhone'] : null),
      websiteUrl: raw(profile is Map ? profile['websiteUrl'] : null),
      area: raw(data?['area']),
      coordinates: _coordinates(profile is Map ? profile['coordinates'] : null),
      logoUrl: switch (profile is Map ? profile['logoUrl'] : null) {
        final String url when url.isNotEmpty => url,
        _ => null,
      },
    );
  }

  static Map<String, double>? _coordinates(Object? raw) {
    if (raw is! Map) return null;
    final lat = raw['lat'];
    final lng = raw['lng'];
    if (lat is! num || lng is! num) return null;
    return {'lat': lat.toDouble(), 'lng': lng.toDouble()};
  }
}
