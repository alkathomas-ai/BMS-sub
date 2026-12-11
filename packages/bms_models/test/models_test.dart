import 'package:bms_models/bms_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const asset = AssetRef(
    stationId: 'porter1',
    stationName: 'Porter1',
    kind: AssetKind.bay,
    cabinetId: 'C1',
    bayNumber: 4,
  );

  test('AssetRef labels match the designs', () {
    expect(asset.shortLabel, 'C1 · Bay 4');
    expect(asset.label, 'Porter1 · C1 · Bay 4');
  });

  test('WorkOrder JSON round-trip keeps nested data', () {
    final wo = WorkOrder(
      id: 'WO-1042',
      title: 'Cell over-temperature',
      asset: asset,
      priority: Priority.high,
      status: WorkOrderStatus.enRoute,
      createdAt: DateTime.utc(2026, 12, 7, 9, 41),
      dueAt: DateTime.utc(2026, 12, 7, 13, 41),
      createdById: 'u-vikram',
      events: [WorkOrderEvent(at: DateTime.utc(2026, 12, 7, 9, 41), title: 'Created · High')],
      resolution: const Resolution(summary: 'Fan replaced', minutes: 32, parts: ['Cabinet fan 92 mm × 1']),
    );
    final back = WorkOrder.fromJson(wo.toJson());
    expect(back, wo);
  });

  test('status helpers', () {
    expect(WorkOrderStatus.closed.isOpen, isFalse);
    expect(WorkOrderStatus.enRoute.isActiveForEngineer, isTrue);
    expect(Priority.high.sla, const Duration(hours: 4));
    expect(UserRole.inventoryManager.isWebConsoleRole, isTrue);
    expect(UserRole.serviceEngineer.isWebConsoleRole, isFalse);
  });

  test('Station counts bays by state', () {
    const s = Station(
      id: 'p',
      name: 'P',
      area: 'A',
      cabinets: [
        Cabinet(
          id: 'C1',
          stationId: 'p',
          bays: [
            Bay(cabinetId: 'C1', number: 1, state: BayState.ready),
            Bay(cabinetId: 'C1', number: 2, state: BayState.faulted),
            Bay(cabinetId: 'C1', number: 3, state: BayState.ready),
          ],
        ),
      ],
    );
    expect(s.ready, 2);
    expect(s.faulted, 1);
    expect(s.bay('C1', 2)!.label, 'C1 · Bay 2');
  });

  test('AppUser initials and first name', () {
    const u = AppUser(id: 'x', name: 'Sneha Pillai', phone: '', role: UserRole.stationManager);
    expect(u.firstName, 'Sneha');
    expect(u.initials, 'SP');
  });
}
