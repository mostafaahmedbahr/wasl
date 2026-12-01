class DashboardState {
  const DashboardState({this.period = 'month'});

  final String period;

  DashboardState copyWith({String? period}) => DashboardState(period: period ?? this.period);
}
