enum OrgTab { home, cases, reports, more, addCase }

class OrgNavState {
  const OrgNavState(this.tab);

  final OrgTab tab;
}