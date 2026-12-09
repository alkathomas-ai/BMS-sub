import 'dart:async';

import 'package:bms_models/bms_models.dart';

/// Commands this device sent during the session (Station detail → Activity).
/// The backend does not expose a command history endpoint yet.
class CommandLog {
  final _items = <DeviceCommand>[];
  final _changes = StreamController<List<DeviceCommand>>.broadcast();

  List<DeviceCommand> get items => List.unmodifiable(_items);

  void add(DeviceCommand c) {
    _items.insert(0, c);
    _changes.add(items);
  }

  /// Emits the current list, then every change.
  Stream<List<DeviceCommand>> watch() async* {
    yield items;
    yield* _changes.stream;
  }

  Future<void> dispose() => _changes.close();
}
