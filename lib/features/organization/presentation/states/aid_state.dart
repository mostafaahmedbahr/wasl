import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/models/aid_record.dart';

class AidState {
  const AidState({
    this.filter = 'all',
    this.query = '',
    this.items = DemoCatalog.aidRecords,
    this.selectedId,
  });

  final String filter;
  final String query;
  final List<AidRecord> items;
  final String? selectedId;

  AidState copyWith({
    String? filter,
    String? query,
    List<AidRecord>? items,
    String? selectedId,
  }) =>
      AidState(
        filter: filter ?? this.filter,
        query: query ?? this.query,
        items: items ?? this.items,
        selectedId: selectedId ?? this.selectedId,
      );
}
