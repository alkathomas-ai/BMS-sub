import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';

WorkOrder _wo(WorkOrderStatus s, {bool doorOpened = false}) => WorkOrder(
  id: 'WO-1',
  title: 't',
  asset: const AssetRef(
    stationId: 'station1',
    stationName: 'Station1',
    kind: AssetKind.bay,
    cabinetId: 'C1',
    bayNumber: 4,
  ),
  priority: Priority.high,
  status: s,
  createdAt: DateTime(2026),
  dueAt: DateTime(2026),
  createdById: 'u',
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

  test('door: the engineer opens it once on site; the Station Manager never does', () {
    for (final s in [WorkOrderStatus.onSite, WorkOrderStatus.repairing, WorkOrderStatus.onHold]) {
      expect(WorkOrderWorkflow.can(_wo(s), WorkOrderAction.openDoor, se), isTrue, reason: '$s');
      expect(
        WorkOrderWorkflow.can(_wo(s, doorOpened: true), WorkOrderAction.openDoor, se),
        isTrue,
        reason: 'each opening is logged',
      );
      expect(WorkOrderWorkflow.can(_wo(s), WorkOrderAction.openDoor, st), isFalse);
      expect(WorkOrderWorkflow.can(_wo(s), WorkOrderAction.remoteOpenDoor, sm), isTrue, reason: 'backup remote unlock');
    }
    for (final s in [
      WorkOrderStatus.assigned,
      WorkOrderStatus.accepted,
      WorkOrderStatus.enRoute,
      WorkOrderStatus.resolved,
    ]) {
      expect(WorkOrderWorkflow.can(_wo(s), WorkOrderAction.openDoor, se), isFalse, reason: 'not on site: $s');
    }
    for (final s in WorkOrderStatus.values) {
      expect(
        WorkOrderWorkflow.available(
          _wo(s),
          st,
        ).intersection({WorkOrderAction.openDoor, WorkOrderAction.remoteOpenDoor}),
        isEmpty,
      );
    }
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
