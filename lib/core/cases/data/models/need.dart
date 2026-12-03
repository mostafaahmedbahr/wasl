import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// A single household need (what the family requires, not what was given).
@immutable
class Need {
  const Need({
    required this.type,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.priority,
    this.estimatedCost,
    this.notes,
  });

  final NeedType type;
  final String description;
  final double quantity;
  final NeedUnit unit;
  final NeedPriority priority;

  /// Estimated cost in EGP, when known.
  final double? estimatedCost;
  final String? notes;

  /// Stored as `typeId` for compatibility with case documents written before
  /// [NeedType] existed; `typeNameAr` keeps them readable in the console.
  factory Need.fromMap(Map<String, dynamic> map) {
    return Need(
      type: NeedType.fromBackend(map['typeId'] ?? map['type']),
      description: map['description'] as String? ?? '',
      quantity: parseDouble(map['quantity']) ?? 0,
      unit: enumFromBackend(
        NeedUnit.values,
        map['unit'],
        fallback: NeedUnit.other,
      ),
      priority: enumFromBackend(
        NeedPriority.values,
        map['priority'],
        fallback: NeedPriority.normal,
      ),
      estimatedCost: parseDouble(map['estimatedCost']),
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'typeId': type.backendValue,
    'typeNameAr': type.ar,
    'description': description.trim(),
    'quantity': quantity,
    'unit': unit.backendValue,
    'priority': priority.backendValue,
    'estimatedCost': estimatedCost,
    'notes': notes?.trim(),
  };
}
