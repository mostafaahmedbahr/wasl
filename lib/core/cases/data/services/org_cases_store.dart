import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';

/// What the store holds right now.
@immutable
class OrgCasesSnapshot {
  const OrgCasesSnapshot({
    required this.cases,
    required this.isComplete,
    required this.truncated,
  });

  /// Newest first.
  final List<HouseholdCase> cases;

  /// `false` while later pages are still loading in the background.
  final bool isComplete;

  /// `true` when the organization has more than `maxCases` cases; the
  /// figures then cover the newest ones only.
  final bool truncated;
}

/// One shared, in-memory copy of the organization's cases for the dashboard
/// and reports, so the two screens never read the same documents twice.
///
/// * Loads once per signed-in account, page by page ([pageSize]), and shows
///   the first page while the rest arrives.
/// * When a case is added or changed anywhere in the app ([changes]), reads
///   that one document and patches it in, instead of reloading everything.
/// * [refresh] (pull-to-refresh) reads everything again.
class OrgCasesStore {
  OrgCasesStore(
    this._repository, {
    Stream<String>? changes,
    this.pageSize = 100,
    this.maxCases = 1000,
  }) {
    _changesSub = changes?.listen(_onCaseChanged);
  }

  final OrgCasesRepository _repository;
  final int pageSize;
  final int maxCases;

  final StreamController<OrgCasesSnapshot> _controller =
      StreamController<OrgCasesSnapshot>.broadcast();
  StreamSubscription<String>? _changesSub;

  OrgCasesSnapshot? _current;
  String? _loadedFor;
  Future<OrgCasesSnapshot>? _loading;

  /// Bumped by every full load so an older one stops when a newer starts.
  int _generation = 0;

  /// Latest snapshot, or `null` before the first page.
  OrgCasesSnapshot? get current =>
      _loadedFor == _repository.currentUid ? _current : null;

  /// Every change after the first page: more pages, a patched case, a
  /// refresh.
  Stream<OrgCasesSnapshot> get snapshots => _controller.stream;

  /// Returns once the first page is in. Later calls reuse what is loaded;
  /// a different signed-in account starts over.
  Future<OrgCasesSnapshot> ensureLoaded() {
    final uid = _repository.currentUid;
    if (_loadedFor != uid) {
      _current = null;
      _loading = null;
    }
    final current = _current;
    if (current != null) return Future.value(current);
    return _loading ??= _load(uid);
  }

  /// Reads everything again (pull-to-refresh). Shows the old data until
  /// the first new page arrives.
  Future<OrgCasesSnapshot> refresh() {
    _loading = _load(_repository.currentUid);
    return _loading!;
  }

  Future<OrgCasesSnapshot> _load(String? uid) async {
    final generation = ++_generation;
    try {
      final first = await _repository.page(limit: pageSize);
      if (generation != _generation) return _current ?? _empty;
      _loadedFor = uid;
      _emit(
        OrgCasesSnapshot(
          cases: first.items,
          isComplete: !first.hasMore,
          truncated: false,
        ),
      );
      if (first.hasMore) {
        unawaited(_loadRest(first, generation));
      }
      return _current!;
    } finally {
      if (generation == _generation) _loading = null;
    }
  }

  Future<void> _loadRest(OrgCasesPage previous, int generation) async {
    var page = previous;
    var cases = [...previous.items];
    try {
      while (page.hasMore && cases.length < maxCases) {
        page = await _repository.page(
          after: page.cursor,
          limit: pageSize.clamp(1, maxCases - cases.length),
        );
        if (generation != _generation) return;
        final known = {for (final item in cases) item.id};
        cases = [...cases, ...page.items.where((c) => !known.contains(c.id))];
        _emit(
          OrgCasesSnapshot(
            cases: cases,
            isComplete: !page.hasMore || cases.length >= maxCases,
            truncated: page.hasMore && cases.length >= maxCases,
          ),
        );
      }
    } catch (_) {
      // Keep what was loaded; the next refresh tries again.
      if (generation != _generation) return;
      _emit(OrgCasesSnapshot(cases: cases, isComplete: true, truncated: true));
    }
  }

  Future<void> _onCaseChanged(String caseId) async {
    if (_current == null || _loadedFor != _repository.currentUid) return;
    final HouseholdCase? updated;
    try {
      updated = await _repository.byId(caseId);
    } catch (_) {
      return; // The next refresh corrects it.
    }
    final current = _current;
    if (current == null) return;

    final cases = [...current.cases];
    final index = cases.indexWhere((item) => item.id == caseId);
    if (updated == null) {
      if (index >= 0) cases.removeAt(index);
    } else if (index >= 0) {
      cases[index] = updated;
    } else {
      cases.insert(0, updated);
    }
    _emit(
      OrgCasesSnapshot(
        cases: cases,
        isComplete: current.isComplete,
        truncated: current.truncated,
      ),
    );
  }

  void _emit(OrgCasesSnapshot snapshot) {
    _current = snapshot;
    if (!_controller.isClosed) _controller.add(snapshot);
  }

  static const _empty = OrgCasesSnapshot(
    cases: <HouseholdCase>[],
    isComplete: true,
    truncated: false,
  );

  Future<void> dispose() async {
    await _changesSub?.cancel();
    await _controller.close();
  }
}
