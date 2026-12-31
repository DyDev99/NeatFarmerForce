import 'dart:async';

/// An in-memory list that behaves like a watched database table.
///
/// Mock repositories use it so that screens react to changes in the same way
/// they will with Drift.
class MockStore<T> {
  MockStore(Iterable<T> seed, {required this.latency}) : _items = <T>[...seed];

  final Duration latency;
  final StreamController<List<T>> _changes = StreamController<List<T>>.broadcast();
  List<T> _items;

  List<T> get items => List<T>.unmodifiable(_items);

  /// Emits the current list after [latency], then again after every change.
  Stream<List<T>> watch() => Stream<List<T>>.multi((MultiStreamController<List<T>> listener) {
    final StreamSubscription<List<T>> changes = _changes.stream.listen(listener.add);
    final Timer first = Timer(latency, () => listener.add(items));
    listener.onCancel = () {
      first.cancel();
      return changes.cancel();
    };
  });

  void update(List<T> Function(List<T> items) change) {
    _items = change(<T>[..._items]);
    _changes.add(items);
  }
}
