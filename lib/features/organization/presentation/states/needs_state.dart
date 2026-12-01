import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/models/need_item.dart';

class NeedsState {
  const NeedsState({
    this.category = 'all',
    this.priority = 'all',
    this.query = '',
    this.items = DemoCatalog.needs,
    this.selectedId,
  });

  final String category;
  final String priority;
  final String query;
  final List<NeedItem> items;
  final String? selectedId;

  NeedsState copyWith({
    String? category,
    String? priority,
    String? query,
    List<NeedItem>? items,
    String? selectedId,
  }) =>
      NeedsState(
        category: category ?? this.category,
        priority: priority ?? this.priority,
        query: query ?? this.query,
        items: items ?? this.items,
        selectedId: selectedId ?? this.selectedId,
      );
}
