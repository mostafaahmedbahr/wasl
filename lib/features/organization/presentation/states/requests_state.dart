import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/models/modification_request.dart';

class RequestsState {
  const RequestsState({
    this.status = 'all',
    this.items = DemoCatalog.requests,
    this.selectedId,
  });

  final String status;
  final List<ModificationRequest> items;
  final String? selectedId;

  RequestsState copyWith({
    String? status,
    List<ModificationRequest>? items,
    String? selectedId,
  }) =>
      RequestsState(
        status: status ?? this.status,
        items: items ?? this.items,
        selectedId: selectedId ?? this.selectedId,
      );
}
