import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';

WorkOrder _wo(WorkOrderStatus s, {bool doorRequested = false, bool doorOpened = false}) => WorkOrder(
  id: 'WO-1',
  title: 't',
  asset: const AssetRef(
    stationId: 'porter1',
    stationName: 'Porter1',
    kind: AssetKind.bay,
    cabinetId: 'C1',
    bayNumber: 4,
  ),
  priority: Priority.high,
  status: s,
  createdAt: DateTime(2026),
  dueAt: DateTime(2026),
  createdById: 'u',
  doorRequested: doorRequested,
  doorOpened: doorOpened,
);

void main() {
  const sm = UserRole.serviceManager;
  const se = UserRole.serviceEngineer;
  const st = UserRole.stationManager;

  test('only the Service Manager assigns an unassigned work order', () {
    final wo = _wo(WorkOrderStatus.unassigned);
    expect(WorkOrderWorkflow.can(wo, WorkOrderAction.assign, sm), isTrue);
    expect(WorkOrderWorkflow.can(wo, WorkOrderAction.assign, se), isFalse);
    expect(WorkOrderWorkflow.can(wo, WorkOrderAction.assign, st), isFalse);
  });

  test('engineer happy path follows Accept → Travel → Arrive → Repair → Resolve', () {
    var wo = _wo(WorkOrderStatus.assigned);
    for (final a in [
      WorkOrderAction.accept,
      WorkOrderAction.startTravel,
      WorkOrderAction.arrive,
      WorkOrderAction.startRepair,
      WorkOrderAction.resolve,
    ]) {
      expect(WorkOrderWorkflow.can(wo, a, se), isTrue, reason: '$a from ${wo.status}');
      wo = wo.copyWith(status: WorkOrderWorkflow.next(wo, a));
    }
    expect(wo.status, WorkOrderStatus.resolved);
  });

  test('cannot skip steps', () {
    expect(WorkOrderWorkflow.can(_wo(WorkOrderStatus.assigned), WorkOrderAction.resolve, se), isFalse);
    expect(WorkOrderWorkflow.can(_wo(WorkOrderStatus.repairing), WorkOrderAction.approveAndClose, sm), isFalse);
  });

  test('door: requested once, opened only by the Station Manager after a request', () {
    expect(WorkOrderWorkflow.can(_wo(WorkOrderStatus.onSite), WorkOrderAction.openDoor, st), isFalse);
    final requested = _wo(WorkOrderStatus.onSite, doorRequested: true);
    expect(WorkOrderWorkflow.can(requested, WorkOrderAction.requestDoor, se), isFalse);
    expect(WorkOrderWorkflow.can(requested, WorkOrderAction.openDoor, st), isTrue);
    expect(WorkOrderWorkflow.can(requested, WorkOrderAction.openDoor, se), isFalse);
  });

  test('closed work order: station confirms or reports not fixed', () {
    final closed = _wo(WorkOrderStatus.closed);
    expect(WorkOrderWorkflow.available(closed, st), {
      WorkOrderAction.confirmResolution,
      WorkOrderAction.reportNotFixed,
    });
    expect(WorkOrderWorkflow.next(closed, WorkOrderAction.reportNotFixed), WorkOrderStatus.reopened);
  });

  test('bay stays locked until the Station Manager confirms', () {
    expect(WorkOrderWorkflow.keepsBayLocked(WorkOrderStatus.closed), isTrue);
    expect(WorkOrderWorkflow.keepsBayLocked(WorkOrderStatus.resolved), isTrue);
    expect(WorkOrderWorkflow.keepsBayLocked(WorkOrderStatus.confirmed), isFalse);
  });

  test('labels and groups match the designs', () {
    expect(WorkOrderWorkflow.engineerLabel(WorkOrderStatus.assigned), 'New');
    expect(WorkOrderWorkflow.engineerLabel(WorkOrderStatus.resolved), 'Awaiting verify');
    expect(WorkOrderWorkflow.smGroup(WorkOrderStatus.reopened), 'Assigned');
    expect(WorkOrderWorkflow.smGroup(WorkOrderStatus.onHold), 'Repairing');
    expect(WorkOrderWorkflow.dueFor(Priority.high, DateTime(2026, 1, 1, 9)), DateTime(2026, 1, 1, 13));
  });
}
