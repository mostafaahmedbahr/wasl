enum OrgSection {
  dashboard,
  households,
  cases,
  needs,
  aid,
  requests,
  reports,
  notifications,
  settings,
}

class OrgNavState {
  const OrgNavState(this.section);

  final OrgSection section;

  OrgNavState copyWith(OrgSection section) => OrgNavState(section);
}
