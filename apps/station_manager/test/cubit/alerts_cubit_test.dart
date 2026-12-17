import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/alerts/domain/alert_display.dart';
import 'package:station_manager/features/alerts/domain/wo_display.dart';
import 'package:station_manager/features/alerts/presentation/cubit/alerts_cubit.dart';

import '../helpers/backend.dart';

void main() {
  late BmsMockBackend backend;
  setUp(() => backend = snehaBackend());
  tearDown(() => backend.dispose());

  AlertsCubit build() => AlertsCubit(alerts: backend, workOrders: backend, issues: backend, stations: backend);

  blocTest<AlertsCubit, AlertsState>(
    'loads open alerts, linking each to its work order',
    build: build,
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final s = c.state;
      expect(s.status, ViewStatus.ready);
      expect(s.stationCount, 4);
      expect(s.alerts.every((a) => !a.resolved), isTrue);
      final door = s.alerts.firstWhere((a) => a.workOrderId == 'WO-1039');
      expect(s.workOrderFor(door)?.status, WorkOrderStatus.escalated);
      final overTemp = s.alerts.firstWhere((a) => a.code == 'BMS_E12');
      expect(s.workOrderFor(overTemp), isNull, reason: 'not reported yet → "Raise work order"');
    },
  );

  blocTest<AlertsCubit, AlertsState>(
    'switches to the read-only work orders view, open ones first',
    build: build,
    act: (c) async {
      await flush();
      c.setView(AlertsView.workOrders);
    },
    verify: (c) {
      expect(c.state.view, AlertsView.workOrders);
      final list = c.state.sortedWorkOrders;
      final firstClosed = list.indexWhere((w) => !w.status.isOpen);
      if (firstClosed >= 0) expect(list.skip(firstClosed).every((w) => !w.status.isOpen), isTrue);
    },
  );

  test('All · Open · Closed really filter, and the stats add up', () async {
    final c = build();
    addTearDown(c.close);
    await flush();
    c.setView(AlertsView.workOrders);
    final s = c.state;
    final stats = s.woStats;
    expect(stats.open + stats.closed, s.workOrders.length);
    expect(stats.escalated, greaterThanOrEqualTo(1), reason: 'WO-1039 is escalated');
    c.setWoFilter(WoFilter.open);
    expect(c.state.filteredWorkOrders.length, stats.open);
    expect(c.state.filteredWorkOrders.every((w) => w.status.isOpen), isTrue);
    c.setWoFilter(WoFilter.closed);
    expect(c.state.filteredWorkOrders.length, stats.closed);
    expect(c.state.filteredWorkOrders.every((w) => !w.status.isOpen), isTrue);
    c.setWoFilter(WoFilter.all);
    expect(c.state.filteredWorkOrders.length, s.workOrders.length);
  });

  group('door rule (the Station Manager never opens the door)', () {
    Alert alert(String title, {String? detail}) => Alert(
      id: 'a',
      title: title,
      detail: detail,
      stationId: 'station1',
      location: 'Station1 · C1 · Bay 4',
      source: AlertSource.controller,
      severity: AlertSeverity.warning,
      raisedAt: DateTime(2026),
      cabinetId: 'C1',
      bayNumber: 4,
    );

    test('door requests are hidden, old and new style', () {
      expect(isHiddenDoorAlert(alert('Riya needs C1 · Bay 4 opened')), isTrue);
      expect(isHiddenDoorAlert(alert('Door request', detail: 'Tap to open the door for WO-1042')), isTrue);
      expect(isHiddenDoorAlert(alert('Riya asked you to open the door')), isTrue);
      expect(isHiddenDoorAlert(alert('Cell over-temperature')), isFalse);
    });

    test('door openings read "C1-B4 door opened by Riya (Engineer)"', () {
      expect(alertTitle(alert('Door opened by Riya'), null), 'C1-B4 door opened by Riya (Engineer)');
      expect(alertTitle(alert('Riya opened Bay 4 on site'), null), 'C1-B4 door opened by Riya (Engineer)');
      expect(alertTitle(alert('C1 · Bay 4 door opened by Riya'), null), 'C1-B4 door opened by Riya (Engineer)');
      expect(isDoorOpenedText('Door opened on site'), isTrue);
      expect(isDoorOpenedText('Door opened remotely'), isTrue);
      expect(alertTitle(alert('Cell over-temperature'), null), 'Cell over-temperature');
    });

    test('timeline drops door requests and credits the engineer', () {
      final now = DateTime(2026, 12, 15, 10);
      final wo = WorkOrder(
        id: 'WO-1',
        title: 'Cell over-temperature',
        asset: const AssetRef(
          stationId: 'station1',
          stationName: 'Station1',
          kind: AssetKind.bay,
          cabinetId: 'C1',
          bayNumber: 4,
        ),
        priority: Priority.high,
        status: WorkOrderStatus.repairing,
        createdAt: now.subtract(const Duration(hours: 1)),
        dueAt: now.add(const Duration(hours: 3)),
        createdById: 'u-vikram',
        assigneeName: 'Riya Nair',
        events: [
          WorkOrderEvent(
            at: now.subtract(const Duration(minutes: 50)),
            title: 'Assigned to Riya Nair',
            actorName: 'Vikram',
          ),
          WorkOrderEvent(
            at: now.subtract(const Duration(minutes: 20)),
            title: 'Asked the station to open the door',
            actorName: 'Riya Nair',
          ),
          WorkOrderEvent(
            at: now.subtract(const Duration(minutes: 15)),
            title: 'Door opened by Sneha',
            actorName: 'Sneha Pillai',
          ),
        ],
      );
      final entries = woTimeline(
        wo,
        const WoPeople(serviceManager: 'Vikram Krishnan', reporter: 'Sneha Pillai', engineer: 'Riya Nair'),
        now,
      );
      expect(entries.map((e) => e.title), ['Assigned to Riya (Engineer)', 'C1-B4 door opened by Riya (Engineer)']);
      expect(entries.first.subtitle, contains('Vikram (Service manager)'));
      expect(entries.any((e) => e.title.contains('open the door')), isFalse);
    });
  });

  test('fix time label', () {
    expect(fixTimeLabel(45), '45m');
    expect(fixTimeLabel(68), '1h 08m');
  });

  test('status labels use the Station Manager wording', () {
    expect(woStatusLabel(WorkOrderStatus.unassigned), 'New');
    expect(woStatusLabel(WorkOrderStatus.confirmed), 'Closed');
    expect(woStatusLabel(WorkOrderStatus.enRoute), 'En route');
  });
}
