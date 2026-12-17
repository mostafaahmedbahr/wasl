import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/backend_enum.dart';

/// What a donor gives in kind (INK-1). Stored by [backendValue].
enum InKindCategory implements BackendEnum {
  clothes('clothes'),
  furniture('furniture'),
  appliances('appliances'),
  food('food'),
  school('school'),
  medical('medical'),
  toys('toys'),
  other('other');

  const InKindCategory(this.backendValue);

  @override
  final String backendValue;

  static InKindCategory fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: other);
}

enum InKindCondition implements BackendEnum {
  brandNew('new'),
  good('good'),
  used('used');

  const InKindCondition(this.backendValue);

  @override
  final String backendValue;

  static InKindCondition fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: used);
}

/// Who moves the goods: the charity collects, or the donor brings them.
enum InKindHandover implements BackendEnum {
  pickup('pickup'),
  dropoff('dropoff');

  const InKindHandover(this.backendValue);

  @override
  final String backendValue;

  static InKindHandover fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: pickup);
}

/// Stored status. A lapsed claim is not stored: see
/// [InKindOffer.isClaimLapsed].
enum InKindStatus implements BackendEnum {
  open('open'),
  claimed('claimed'),
  received('received'),
  cancelled('cancelled');

  const InKindStatus(this.backendValue);

  @override
  final String backendValue;

  static InKindStatus fromBackend(Object? raw) =>
      enumFromBackend(values, raw, fallback: cancelled);
}

/// What the screens show: the stored status, with a lapsed claim shown as
/// open (INK-11).
enum InKindStage { open, claimed, received, cancelled }

@immutable
class InKindPhoto {
  const InKindPhoto({required this.url, required this.publicId});

  final String url;
  final String publicId;

  Map<String, String> toMap() => {'url': url, 'publicId': publicId};

  static InKindPhoto? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final url = raw['url'];
    if (url is! String || url.isEmpty) return null;
    final publicId = raw['publicId'];
    return InKindPhoto(url: url, publicId: publicId is String ? publicId : '');
  }
}

/// `inKindOffers/{id}` (docs v1.10). Holds no name or phone: those live in
/// [InKindContact], readable only by the charity holding the claim.
@immutable
class InKindOffer {
  const InKindOffer({
    required this.id,
    required this.donorUid,
    required this.category,
    required this.condition,
    required this.title,
    required this.governorate,
    required this.handover,
    required this.status,
    this.quantity = '',
    this.description = '',
    this.photos = const <InKindPhoto>[],
    this.area,
    this.claimedOrgId,
    this.claimedOrgName,
    this.claimedAt,
    this.claimCounts = const <String, int>{},
    this.receivedAt,
    this.cancelledAt,
    this.createdAt,
  });

  static const String collection = 'inKindOffers';

  /// INK-11: a claim not received within this long opens the offer to the
  /// other charities again.
  static const Duration claimHold = Duration(days: 7);

  /// INK-12: claims one charity may make on the same offer.
  static const int maxClaimsPerCharity = 2;

  static const int maxPhotos = 4;

  final String id;
  final String donorUid;
  final InKindCategory category;
  final InKindCondition condition;
  final String title;
  final String quantity;
  final String description;
  final List<InKindPhoto> photos;

  /// `EgyptLocations` ids.
  final String governorate;
  final String? area;
  final InKindHandover handover;
  final InKindStatus status;
  final String? claimedOrgId;
  final String? claimedOrgName;
  final DateTime? claimedAt;

  /// Claims made so far, by charity id (INK-12).
  final Map<String, int> claimCounts;
  final DateTime? receivedAt;
  final DateTime? cancelledAt;
  final DateTime? createdAt;

  /// When the claim stops holding the offer (INK-11); null when unclaimed.
  DateTime? get claimLapsesAt =>
      status == InKindStatus.claimed ? claimedAt?.add(claimHold) : null;

  /// Claimed a week ago or more and still not received (INK-11): open to
  /// the other charities again, and to the claimer itself while it has a
  /// claim left (INK-12). The claimer may still mark it received until
  /// someone claims it.
  bool isClaimLapsed(DateTime now) {
    final lapsesAt = claimLapsesAt;
    return lapsesAt != null && !now.isBefore(lapsesAt);
  }

  /// No charity holds it now: open, or its claim lapsed. It stays so until
  /// it is received or withdrawn; there is no expiry.
  bool isOpenAt(DateTime now) =>
      status == InKindStatus.open || isClaimLapsed(now);

  int claimsBy(String? orgId) => orgId == null ? 0 : claimCounts[orgId] ?? 0;

  /// [orgId] used up its claims on this offer (INK-12).
  bool claimsUsedUpBy(String? orgId) => claimsBy(orgId) >= maxClaimsPerCharity;

  /// [orgId] may claim it now (INK-4, INK-11, INK-12).
  bool canBeClaimedBy(String? orgId, DateTime now) =>
      isOpenAt(now) && !claimsUsedUpBy(orgId);

  InKindStage stageAt(DateTime now) => isClaimLapsed(now)
      ? InKindStage.open
      : switch (status) {
          InKindStatus.open => InKindStage.open,
          InKindStatus.claimed => InKindStage.claimed,
          InKindStatus.received => InKindStage.received,
          InKindStatus.cancelled => InKindStage.cancelled,
        };

  bool isClaimedBy(String? orgId) =>
      orgId != null &&
      claimedOrgId == orgId &&
      (status == InKindStatus.claimed || status == InKindStatus.received);

  /// The donor may withdraw it (INK-6).
  bool canCancelAt(DateTime now) =>
      status == InKindStatus.open || status == InKindStatus.claimed;

  /// Newest first by creation.
  static int newestFirst(InKindOffer a, InKindOffer b) =>
      (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0));

  InKindOffer copyWith({
    InKindStatus? status,
    String? claimedOrgId,
    String? claimedOrgName,
    DateTime? claimedAt,
    Map<String, int>? claimCounts,
    bool clearClaim = false,
    DateTime? receivedAt,
    DateTime? cancelledAt,
  }) => InKindOffer(
    id: id,
    donorUid: donorUid,
    category: category,
    condition: condition,
    title: title,
    quantity: quantity,
    description: description,
    photos: photos,
    governorate: governorate,
    area: area,
    handover: handover,
    status: status ?? this.status,
    claimedOrgId: clearClaim ? null : claimedOrgId ?? this.claimedOrgId,
    claimedOrgName: clearClaim ? null : claimedOrgName ?? this.claimedOrgName,
    claimedAt: clearClaim ? null : claimedAt ?? this.claimedAt,
    claimCounts: claimCounts ?? this.claimCounts,
    receivedAt: receivedAt ?? this.receivedAt,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    createdAt: createdAt,
  );

  factory InKindOffer.fromMap(String id, Map<String, dynamic> data) {
    final rawCounts = data['claimCounts'];
    return InKindOffer(
      id: id,
      donorUid: _text(data['donorUid']) ?? '',
      category: InKindCategory.fromBackend(data['category']),
      condition: InKindCondition.fromBackend(data['condition']),
      title: _text(data['title']) ?? '',
      quantity: _text(data['quantity']) ?? '',
      description: _text(data['description']) ?? '',
      photos: [
        for (final raw in (data['photos'] as List?) ?? const [])
          ?InKindPhoto.fromMap(raw),
      ],
      governorate: _text(data['governorate']) ?? '',
      area: _text(data['area']),
      handover: InKindHandover.fromBackend(data['handover']),
      status: InKindStatus.fromBackend(data['status']),
      claimedOrgId: _text(data['claimedOrgId']),
      claimedOrgName: _text(data['claimedOrgName']),
      claimedAt: _date(data['claimedAt']),
      claimCounts: {
        if (rawCounts is Map)
          for (final entry in rawCounts.entries)
            if (entry.key is String && entry.value is num)
              entry.key as String: (entry.value as num).toInt(),
      },
      receivedAt: _date(data['receivedAt']),
      cancelledAt: _date(data['cancelledAt']),
      createdAt: _date(data['createdAt']),
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static DateTime? _date(Object? value) => switch (value) {
    Timestamp() => value.toDate(),
    DateTime() => value,
    _ => null,
  };
}

/// `inKindOffers/{id}/private/contact` (INK-2).
@immutable
class InKindContact {
  const InKindContact({
    required this.donorName,
    required this.phone,
    this.addressDetails = '',
  });

  static const String collection = 'private';
  static const String docId = 'contact';

  final String donorName;
  final String phone;
  final String addressDetails;

  factory InKindContact.fromMap(Map<String, dynamic> data) => InKindContact(
    donorName: (data['donorName'] as String?)?.trim() ?? '',
    phone: (data['phone'] as String?)?.trim() ?? '',
    addressDetails: (data['addressDetails'] as String?)?.trim() ?? '',
  );
}

/// `inKindOffers/{id}/private/claimer` (INK-10): the profile of the
/// charity holding the claim, copied from `users/{orgId}` with each claim
/// because donors cannot read charity accounts. The account keeps only the
/// last 4 digits of its phone (REG-3); [phone] is the public contact phone
/// of its profile.
@immutable
class InKindClaimer {
  const InKindClaimer({
    required this.orgId,
    required this.orgName,
    required this.phone,
    this.nameEn = '',
    this.about = '',
    this.contactName = '',
    this.addressDetails = '',
    this.contactEmail = '',
    this.websiteUrl = '',
    this.governorate = '',
    this.area = '',
    this.latitude,
    this.longitude,
    this.logoUrl,
  });

  static const String docId = 'claimer';

  final String orgId;

  /// Arabic name (or the account name), as on the claim.
  final String orgName;
  final String nameEn;
  final String about;
  final String phone;
  final String contactName;
  final String addressDetails;
  final String contactEmail;
  final String websiteUrl;

  /// `EgyptLocations` ids.
  final String governorate;
  final String area;
  final double? latitude;
  final double? longitude;
  final String? logoUrl;

  bool get hasCoordinates => latitude != null && longitude != null;

  factory InKindClaimer.fromMap(Map<String, dynamic> data) {
    String text(Object? value) => value is String ? value.trim() : '';
    double? number(Object? value) => value is num ? value.toDouble() : null;
    final logo = text(data['logoUrl']);
    final coordinates = data['coordinates'];
    return InKindClaimer(
      orgId: text(data['orgId']),
      orgName: text(data['orgName']),
      nameEn: text(data['nameEn']),
      about: text(data['about']),
      phone: text(data['phone']),
      contactName: text(data['contactName']),
      addressDetails: text(data['addressDetails']),
      contactEmail: text(data['contactEmail']),
      websiteUrl: text(data['websiteUrl']),
      governorate: text(data['governorate']),
      area: text(data['area']),
      latitude: coordinates is Map ? number(coordinates['lat']) : null,
      longitude: coordinates is Map ? number(coordinates['lng']) : null,
      logoUrl: logo.isEmpty ? null : logo,
    );
  }
}

/// What the charity types when it claims (INK-10): who will collect it.
/// The phone comes from its profile.
@immutable
class InKindClaimDetails {
  const InKindClaimDetails({this.contactName = ''});

  final String contactName;
}
