import 'package:bms_models/bms_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/app/routes.dart';
import 'package:station_manager/features/bay_control/domain/bay_series.dart';
import 'package:station_manager/features/bay_control/domain/bay_timeline.dart';
import 'package:station_manager/features/bay_control/domain/bay_view.dart';

import '../helpers/test_app.dart';

final _now = DateTime(2026, 12, 15, 10);
const _pack = Pack(id: 'PK-127', soc: 72, tempC: 61, cycles: 812);

Bay _bay({BayState state = BayState.ready, Pack? pack = _pack, bool locked = false, String? wo, String? code}) => Bay(
  cabinetId: 'C1',
  number: 4,
  state: state,
  pack: pack,
  lockedOut: locked,
  workOrderId: wo,
  faultCode: code,
  faultSince: code == null ? null : _now.subtract(const Duration(minutes: 49)),
);

BayView _view(Bay bay, {WorkOrder? wo}) => BayView(
  station: Station(
    id: 'station1',
    name: 'Station1',
    area: 'MG Road · Kochi',
    cabinets: [
      Cabinet(id: 'C1', stationId: 'station1', bays: [bay]),
    ],
  ),
  bay: bay,
  workOrder: wo,
  issue: null,
  serviceManager: 'Vikram',
  now: _now,
);

WorkOrder _wo(WorkOrderStatus status, {bool doorOpened = false}) => WorkOrder(
  id: 'WO-1042',
  title: 'Cell over-temperature',
  asset: const AssetRef(
    stationId: 'station1',
    stationName: 'Station1',
    kind: AssetKind.bay,
    cabinetId: 'C1',
    bayNumber: 4,
  ),
  priority: Priority.high,
  status: status,
  createdAt: DateTime(2026, 12, 15, 9, 12),
  dueAt: DateTime(2026, 12, 15, 13),
  createdById: 'u-sneha',
  issueId: 'IS-1',
  assigneeName: 'Riya Nair',
  doorOpened: doorOpened,
  events: [
    WorkOrderEvent(at: DateTime(2026, 12, 15, 9, 12), title: 'Reported by Sneha'),
    WorkOrderEvent(at: DateTime(2026, 12, 15, 9, 20), title: 'Assigned to Riya Nair', status: WorkOrderStatus.assigned),
    if (doorOpened) WorkOrderEvent(at: DateTime(2026, 12, 15, 9, 33), title: 'Door opened by Riya'),
  ],
);

void main() {
  group('BayView.screen', () {
    test('maps bay + work order to the six layouts', () {
      expect(_view(_bay(state: BayState.faulted, code: 'BMS_E12')).screen, BayScreen.faultNew);
      expect(
        _view(
          _bay(state: BayState.faulted, code: 'BMS_E12', locked: true, wo: 'WO-1042'),
          wo: _wo(WorkOrderStatus.repairing),
        ).screen,
        BayScreen.fixInProgress,
      );
      expect(_view(_bay()).screen, BayScreen.ready);
      expect(_view(_bay(state: BayState.charging)).screen, BayScreen.charging);
      expect(_view(_bay(state: BayState.reserved)).screen, BayScreen.reserved);
      expect(_view(_bay(state: BayState.empty, pack: null)).screen, BayScreen.empty);
    });

    test('unlock waits for the fix to be confirmed', () {
      final v = _view(
        _bay(state: BayState.faulted, locked: true, wo: 'WO-1042'),
        wo: _wo(WorkOrderStatus.repairing),
      );
      expect(v.returnToService, (false, 'Only after the fix is confirmed'));
      expect(v.canLock, isFalse);
    });
  });

  group('fixTimeline', () {
    test('repairing: names carry roles, the door shows as an engineer entry', () {
      final steps = fixTimeline(
        _view(
          _bay(state: BayState.faulted, locked: true, wo: 'WO-1042'),
          wo: _wo(WorkOrderStatus.repairing, doorOpened: true),
        ),
      );
      expect(steps.map((s) => s.title), [
        'You reported it',
        'Vikram (Service manager) assigned Riya (Engineer)',
        'Riya (Engineer) opened Bay 4 on site · 09:33',
        'Riya (Engineer) is repairing',
        'Vikram (Service manager) verifies',
        'You confirm the fix',
      ]);
      expect(steps.map((s) => s.state), [
        FixStepState.done,
        FixStepState.done,
        FixStepState.done,
        FixStepState.current,
        FixStepState.future,
        FixStepState.future,
      ]);
    });

    test('no door entry until the engineer opens it', () {
      final steps = fixTimeline(_view(_bay(locked: true, wo: 'WO-1042'), wo: _wo(WorkOrderStatus.onSite)));
      expect(steps.any((s) => s.title.contains('opened Bay')), isFalse);
    });
  });

  group('derived series', () {
    test('temperature ends at the live reading', () {
      final s = temperatureToday(_pack, _now);
      expect(s.points.last, 61);
      expect(s.rise, greaterThan(0));
    });

    test('charge plan: 64% is ~26 min from swap-ready, dotted after now', () {
      final p = chargePlan(const Pack(id: 'PK-133', soc: 64, tempC: 36), _now);
      expect(p.minutesToReady, 26);
      expect(p.minutesToFull, 26 + 20);
      expect(p.points.last, closeTo(100, 0.01));
      expect(p.solidUntil, inInclusiveRange(0, p.points.length - 1));
    });
  });

  group('Bay screen', () {
    setUp(setUpDi);
    tearDown(tearDownDi);

    Future<void> open(WidgetTester tester, String cab, int bay) async {
      await signInSneha();
      await pumpApp(tester, initialLocation: Routes.bay('station1', cab, bay));
    }

    testWidgets('fault: no door button, ⋯ sheet opens', (tester) async {
      await open(tester, 'C1', 4);
      expect(find.text('Bay 4 · Cabinet 1'), findsOneWidget);
      expect(find.textContaining('Open door'), findsNothing);
      expect(find.textContaining('open the door'), findsNothing);
      await tester.tap(find.bySemanticsLabel('More options'));
      await settle(tester);
      expect(find.text('Bay info'), findsOneWidget);
      expect(find.text('Bay history'), findsOneWidget);
      expect(find.text('Report issue'), findsOneWidget);
    });

    testWidgets('fix in progress shows the timeline and work order buttons', (tester) async {
      await open(tester, 'C2', 6);
      expect(find.text('Fix in progress'), findsOneWidget);
      expect(find.text('Locked · fault'), findsOneWidget);
      expect(find.text('Work order'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
    });

    testWidgets('ready, charging, reserved and empty render', (tester) async {
      await open(tester, 'C1', 1);
      expect(find.text('Ready to swap'), findsOneWidget);
      expect(find.text('Recent swaps here'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(tester, 'C1', 7);
      expect(find.text('Charging now'), findsOneWidget);
      expect(find.text('Until swap-ready'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(tester, 'C1', 5);
      expect(find.text('Release hold'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(tester, 'C2', 8);
      expect(find.text('No pack'), findsOneWidget);
    });
  });
}
