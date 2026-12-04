import 'dart:async';

/// Emits the latest value of every stream in [streams] as a list, once each
/// has emitted at least once, and again whenever any of them emits. An empty
/// [streams] emits one empty list. Errors pass through; the result closes
/// when all of them close.
Stream<List<T>> combineLatestList<T>(List<Stream<T>> streams) {
  if (streams.isEmpty) return Stream<List<T>>.value(<T>[]);
  late StreamController<List<T>> controller;
  final subscriptions = <StreamSubscription<T>>[];
  final values = List<T?>.filled(streams.length, null);
  final seen = List<bool>.filled(streams.length, false);
  var open = streams.length;

  controller = StreamController<List<T>>(
    onListen: () {
      for (var i = 0; i < streams.length; i++) {
        subscriptions.add(
          streams[i].listen(
            (value) {
              values[i] = value;
              seen[i] = true;
              if (seen.every((s) => s)) {
                controller.add(List<T>.unmodifiable(values.cast<T>()));
              }
            },
            onError: controller.addError,
            onDone: () {
              if (--open == 0) controller.close();
            },
          ),
        );
      }
    },
    onPause: () {
      for (final s in subscriptions) {
        s.pause();
      }
    },
    onResume: () {
      for (final s in subscriptions) {
        s.resume();
      }
    },
    onCancel: () async {
      await Future.wait(subscriptions.map((s) => s.cancel()));
    },
  );
  return controller.stream;
}

/// [combineLatestList] for two streams of different types.
Stream<R> combineLatest2<A, B, R>(
  Stream<A> first,
  Stream<B> second,
  R Function(A a, B b) combine,
) {
  return combineLatestList<Object?>([
    first,
    second,
  ]).map((values) => combine(values[0] as A, values[1] as B));
}
