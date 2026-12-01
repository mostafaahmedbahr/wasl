class DonorCasesState {
  const DonorCasesState({
    this.query = '',
    this.category = 'all',
    this.urgentOnly = false,
    this.selectedCaseId,
  });

  final String query;
  final String category;
  final bool urgentOnly;
  final String? selectedCaseId;

  DonorCasesState copyWith({
    String? query,
    String? category,
    bool? urgentOnly,
    String? selectedCaseId,
    bool clearSelection = false,
  }) =>
      DonorCasesState(
        query: query ?? this.query,
        category: category ?? this.category,
        urgentOnly: urgentOnly ?? this.urgentOnly,
        selectedCaseId: clearSelection ? null : (selectedCaseId ?? this.selectedCaseId),
      );
}
