import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:station_manager/features/inventory/presentation/widgets/inventory_sheets.dart';

import '../helpers/backend.dart';

void main() {
  late BmsMockBackend backend;
  setUp(() => backend = snehaBackend());
  tearDown(() => backend.dispose());

  blocTest<InventoryCubit, InventoryState>(
    'loads stock (low stock first) and requests',
    build: () => InventoryCubit(backend),
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      expect(c.state.status, ViewStatus.ready);
      expect(c.state.sortedStock.first.lowStock, isTrue);
      expect(c.state.requests.map((r) => r.displayId), contains('TR-218'));
    },
  );

  blocTest<InventoryCubit, InventoryState>(
    'requesting packs shows the sent banner and a new tracked request',
    build: () => InventoryCubit(backend),
    act: (c) async {
      await flush();
      expect(await c.requestPacks('station2', 4), isTrue);
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final sent = c.state.lastSent!;
      expect(sent.id, startsWith('REQ-'));
      expect(sent.quantity, 4);
      expect(sent.stage, TransferStage.requested);
      expect(c.state.sortedRequests.first.id, sent.id);
    },
  );

  blocTest<InventoryCubit, InventoryState>(
    'a second pending request for the same station is refused with a message',
    build: () => InventoryCubit(backend),
    act: (c) async {
      await flush();
      await c.requestPacks('station2', 4);
      expect(await c.requestPacks('station2', 2), isFalse);
    },
    verify: (c) => expect(c.state.error, 'This station already has a pending request.'),
  );

  blocTest<InventoryCubit, InventoryState>(
    'confirming every pack marks the transfer received',
    build: () => InventoryCubit(backend),
    act: (c) async {
      await flush();
      final tr = c.state.requests.firstWhere((r) => r.displayId == 'TR-218');
      await c.receive(tr, received: [for (final p in tr.packs) p.packId]);
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final tr = c.state.requests.firstWhere((r) => r.displayId == 'TR-218');
      expect(tr.stage, TransferStage.received);
      expect(c.state.notice, startsWith('Confirmed'));
    },
  );

  blocTest<InventoryCubit, InventoryState>(
    'reporting missing packs raises a discrepancy notice',
    build: () => InventoryCubit(backend),
    act: (c) async {
      await flush();
      final tr = c.state.requests.firstWhere((r) => r.displayId == 'TR-218');
      await c.receive(tr, received: [tr.packs.first.packId], missing: [tr.packs.last.packId]);
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) => expect(c.state.notice, contains('missing')),
  );

  test('default quantity fills the empty bays within 1…16', () {
    StationStock s(int empty) =>
        StationStock(stationId: 's', stationName: 'S', ready: 1, charging: 0, empty: empty, fault: 0);
    expect(defaultQuantity(s(9)), 9);
    expect(defaultQuantity(s(0)), 1);
    expect(defaultQuantity(s(30)), 16);
  });
}
