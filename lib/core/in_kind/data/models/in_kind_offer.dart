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

/// Stored status. "Expired" is not stored: see [InKindOffer.isExpired].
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

/// What the screens show: the stored status, or expired (INK-7).
enum InKindStage { open, claimed, received, cancelled, expired }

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
    required this.expiresAt,
    this.quantity = '',
    this.description = '',
    this.photos = const <InKindPhoto>[],
    this.area,
    this.claimedOrgId,
    this.claimedOrgName,
    this.claimedAt,
    this.receivedAt,
    this.cancelledAt,
    this.createdAt,
  });

  static const String collection = 'inKindOffers';

  /// INK-7: an unclaimed offer stops showing after this long.
  static const Duration lifetime = Duration(days: 30);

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
  final DateTime? receivedAt;
  final DateTime? cancelledAt;
  final DateTime? createdAt;
  final DateTime expiresAt;

  bool isExpired(DateTime now) =>
      status == InKindStatus.open && !now.isBefore(expiresAt);

  InKindStage stageAt(DateTime now) => isExpired(now)
      ? InKindStage.expired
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
      !isExpired(now) &&
      (status == InKindStatus.open || status == InKindStatus.claimed);

  /// Newest first by creation.
  static int newestFirst(InKindOffer a, InKindOffer b) =>
      (b.createdAt ?? b.expiresAt).compareTo(a.createdAt ?? a.expiresAt);

  InKindOffer copyWith({
    InKindStatus? status,
    String? claimedOrgId,
    String? claimedOrgName,
    DateTime? claimedAt,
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
    receivedAt: receivedAt ?? this.receivedAt,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    createdAt: createdAt,
    expiresAt: expiresAt,
  );

  factory InKindOffer.fromMap(String id, Map<String, dynamic> data) {
    final createdAt = _date(data['createdAt']);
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
      receivedAt: _date(data['receivedAt']),
      cancelledAt: _date(data['cancelledAt']),
      createdAt: createdAt,
      // A missing date (an old or broken document) counts as expired
      // rather than open forever.
      expiresAt:
          _date(data['expiresAt']) ??
          createdAt?.add(lifetime) ??
          DateTime.fromMillisecondsSinceEpoch(0),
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
