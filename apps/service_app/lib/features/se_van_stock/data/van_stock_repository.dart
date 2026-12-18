import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';

class VanPart extends Equatable {
  const VanPart({required this.name, required this.sku, required this.qty, this.max = 10});
  final String name;
  final String sku;
  final int qty;

  /// Full-van quantity (the "x / max" fill bar).
  final int max;

  /// "Low · 1 or fewer".
  bool get low => qty <= 1;

  VanPart withQty(int q) => VanPart(name: name, sku: sku, qty: q, max: max);

  @override
  List<Object?> get props => [name, sku, qty, max];
}

class VanStock extends Equatable {
  const VanStock({required this.van, required this.depot, required this.parts, this.restockRequested = false});
  final String van;
  final String depot;
  final List<VanPart> parts;
  final bool restockRequested;

  int get lowCount => parts.where((p) => p.low).length;
  int get okCount => parts.length - lowCount;
  int qtyOf(String name) => parts.where((p) => p.name == name).firstOrNull?.qty ?? 0;

  @override
  List<Object?> get props => [van, depot, parts, restockRequested];
}

/// The engineer's van inventory (SE 06). Not modelled by the shared backend
/// yet, so it lives in the Service app.
abstract interface class VanStockRepository {
  Stream<VanStock> watch();
  Future<Result<VanStock>> requestRestock();

  /// Takes parts used on a repair out of the van (`name → qty`).
  Future<Result<VanStock>> consume(Map<String, int> parts);
  Future<void> dispose();
}

class InMemoryVanStockRepository implements VanStockRepository {
  VanStock _value = const VanStock(
    van: 'KL-07 BX 3318',
    depot: 'Kaloor depot',
    parts: [
      VanPart(name: 'Cabinet fan 92 mm', sku: 'FAN-092', qty: 2, max: 4),
      VanPart(name: 'Air filter', sku: 'FLT-200', qty: 0, max: 2),
      VanPart(name: 'Temp sensor NTC', sku: 'NTC-10K', qty: 4, max: 10),
      VanPart(name: 'Door latch assembly', sku: 'LCH-A3', qty: 1, max: 4),
      VanPart(name: 'Fuse 10 A', sku: 'FUS-10A', qty: 6, max: 20),
      VanPart(name: 'Output relay 40 A', sku: 'RLY-40', qty: 1, max: 4),
      VanPart(name: 'DC connector pair', sku: 'CON-DC2', qty: 5, max: 10),
      VanPart(name: 'BMS comms cable', sku: 'CBL-CAN', qty: 3, max: 6),
    ],
  );

  final _changes = StreamController<VanStock>.broadcast(sync: true);

  void _emit(VanStock v) {
    _value = v;
    if (!_changes.isClosed) _changes.add(v);
  }

  @override
  Stream<VanStock> watch() async* {
    yield _value;
    yield* _changes.stream;
  }

  @override
  Future<Result<VanStock>> requestRestock() async {
    if (_value.restockRequested) return const Result.err(ConflictFailure('Restock already requested.'));
    _emit(VanStock(van: _value.van, depot: _value.depot, parts: _value.parts, restockRequested: true));
    return Result.ok(_value);
  }

  @override
  Future<Result<VanStock>> consume(Map<String, int> parts) async {
    _emit(
      VanStock(
        van: _value.van,
        depot: _value.depot,
        restockRequested: _value.restockRequested,
        parts: [for (final p in _value.parts) p.withQty((p.qty - (parts[p.name] ?? 0)).clamp(0, 999))],
      ),
    );
    return Result.ok(_value);
  }

  @override
  Future<void> dispose() => _changes.close();
}
