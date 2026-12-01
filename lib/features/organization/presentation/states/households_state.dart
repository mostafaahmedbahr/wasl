import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/models/household.dart';

class HouseholdsState {
  const HouseholdsState({
    this.query = '',
    this.status = 'all',
    this.items = DemoCatalog.households,
    this.selectedRef,
  });

  final String query;
  final String status;
  final List<Household> items;
  final String? selectedRef;

  HouseholdsState copyWith({
    String? query,
    String? status,
    List<Household>? items,
    String? selectedRef,
  }) =>
      HouseholdsState(
        query: query ?? this.query,
        status: status ?? this.status,
        items: items ?? this.items,
        selectedRef: selectedRef ?? this.selectedRef,
      );
}
