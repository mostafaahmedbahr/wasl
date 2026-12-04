import 'dart:async';

/// Tells open screens that the cases they show changed (for example the
/// cases tab after a case is added from the add tab, which stays alive in
/// the bottom-nav stack).
class CaseChangeNotifier {
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  /// Emits the id of every case that was added or changed.
  Stream<String> get changes => _controller.stream;

  void caseChanged(String caseId) => _controller.add(caseId);

  Future<void> dispose() => _controller.close();
}
