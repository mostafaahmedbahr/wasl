enum OrgTab { home, cases, addCase, reports, more }

class OrgNavState {
  const OrgNavState(this.tab);

  final OrgTab tab;
}