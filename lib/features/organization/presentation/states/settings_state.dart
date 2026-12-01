class SettingsState {
  const SettingsState({this.caseAlerts = true, this.privacyMask = true});

  final bool caseAlerts;
  final bool privacyMask;

  SettingsState copyWith({bool? caseAlerts, bool? privacyMask}) => SettingsState(
        caseAlerts: caseAlerts ?? this.caseAlerts,
        privacyMask: privacyMask ?? this.privacyMask,
      );
}
