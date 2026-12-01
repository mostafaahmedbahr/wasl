class ReportsState {
  const ReportsState({this.type = 'families', this.period = 'month'});

  final String type;
  final String period;

  ReportsState copyWith({String? type, String? period}) =>
      ReportsState(type: type ?? this.type, period: period ?? this.period);
}
