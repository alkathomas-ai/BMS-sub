import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:station_manager/app/di.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/messages/presentation/cubit/thread_cubit.dart';
import 'package:station_manager/features/report_fault/presentation/cubit/report_fault_cubit.dart';
import 'package:station_manager/features/work_orders/presentation/cubit/case_cubit.dart';

import '../helpers/test_app.dart';

/// Waits until [stream] emits a value matching [test].
Future<T> waitFor<T>(Stream<T> stream, bool Function(T) test, {String? reason}) =>
    stream.firstWhere(test).timeout(const Duration(seconds: 10), onTimeout: () => fail('Timed out: $reason'));

/// Waits until [cubit]'s state (current or future) matches [test].
Future<S> waitState<S>(BlocBase<S> cubit, bool Function(S) test, {String? reason}) async =>
    test(cubit.state) ? cubit.state : waitFor(cubit.stream, test, reason: reason);

Future<Bay> bay(String stationId, String cab, int n) async {
  final stations = await GetIt.I<StationRepository>().watchStations().first;
  return stations.firstWhere((s) => s.id == stationId).bay(cab, n)!;
}

/// Workflow A (A1–A13) from the Station Manager's side, against the mock
/// backend and the scenario director (Service Manager + engineer simulated).
void main() {
  late IssueRepository issues;
  late WorkOrderRepository workOrders;

  setUp(() async {
    await setUpDi();
    await signInSneha();
    issues = GetIt.I<IssueRepository>();
    workOrders = GetIt.I<WorkOrderRepository>();
  });
  tearDown(tearDownDi);

  CaseCubit caseFor(String woId) {
    final c = di<CaseCubit>(param1: (issueId: null, workOrderId: woId));
    addTearDown(c.close);
    return c;
  }

  /// A1–A10: report → question → reply → WO → engineer → door → closed.
  Future<WorkOrder> runToClosed() async {
    // A1/A2: the faulted bay is pre-selected; add evidence and submit.
    final report = di<ReportFaultCubit>(param1: (stationId: null, cabinetId: null, bay: null, chargerId: null));
    addTearDown(report.close);
    await waitState(report, (s) => s.status == ViewStatus.ready && s.faultType != null, reason: 'report ready');
    expect(report.state.stationId, 'station1');
    expect(report.state.assetLabel, 'C1 · Bay 4');
    expect(report.state.faultType, 'Cell over-temp');
    report
      ..notesChanged('Bay is hot to touch, fan sounds weak')
      ..togglePhoto();
    await report.submit();
    final issue = report.state.submitted;
    expect(issue, isNotNull, reason: report.state.error);
    expect(issue!.asset.label, 'Station1 · C1 · Bay 4');
    expect((await bay('station1', 'C1', 4)).lockedOut, isTrue, reason: 'reporting locks the bay');

    // A3/A4: the Service Manager asks a question; Sneha replies in the thread.
    await waitFor(issues.watchIssue(issue.id), (i) => i?.status == IssueStatus.asked, reason: 'question asked');
    final thread = di<ThreadCubit>(param1: (issueId: issue.id, workOrderId: null));
    addTearDown(thread.close);
    await waitState(thread, (s) => s.status == ViewStatus.ready, reason: 'thread ready');
    expect(thread.state.messages.any((m) => m.text.contains('fan')), isTrue);
    expect(await thread.send('Yes, the fan is running but slow.'), isTrue);

    // A5–A8: converted to WO-1042, assigned to Riya, who travels and arrives.
    final converted = await waitFor(
      issues.watchIssue(issue.id),
      (i) => i?.status == IssueStatus.converted && i?.workOrderId != null,
      reason: 'converted',
    );
    final woId = converted!.workOrderId!;
    expect(woId, 'WO-1042');
    // A8/A9: Riya opens the bay door herself from the Service app once on
    // site. Sneha never opens it; she only sees it logged and notified.
    final opened = await waitFor(
      workOrders.watchWorkOrder(woId),
      (w) => w?.events.any((e) => e.title == 'Door opened on site') ?? false,
      reason: 'door opened by the engineer',
    );
    expect(opened!.assigneeName, 'Riya Nair');
    expect(opened.events.firstWhere((e) => e.title == 'Door opened on site').actorName, 'Riya Nair');
    final notes = await GetIt.I<NotificationRepository>().watchNotifications().first;
    expect(notes.map((n) => n.title), contains('C1 · Bay 4 door opened by Riya'));
    final doorCase = caseFor(woId);
    await waitState(doorCase, (s) => s.workOrder?.doorOpened ?? false, reason: 'case sees the door');
    expect(
      doorCase.view!.timeline.map((i) => i.title),
      contains('Riya (Engineer) opened Bay 4 on site'),
    );

    // A11/A12: repair, resolve, Service Manager approves and closes.
    final closed = await waitFor(
      workOrders.watchWorkOrder(woId),
      (w) => w?.status == WorkOrderStatus.closed,
      reason: 'closed',
    );
    expect((await bay('station1', 'C1', 4)).lockedOut, isTrue, reason: 'closing alone keeps the bay locked');
    return closed!;
  }

  test('A1–A13: report to confirmed fix, bay back in service', () async {
    final wo = await runToClosed();
    final caseCubit = caseFor(wo.id);
    await waitState(caseCubit, (s) => s.workOrder?.status == WorkOrderStatus.closed, reason: 'case ready');
    expect(caseCubit.view!.canConfirm, isTrue);

    // A13: confirm the fix.
    await caseCubit.confirmResolution();
    final confirmed = await waitFor(
      workOrders.watchWorkOrder(wo.id),
      (w) => w?.status == WorkOrderStatus.confirmed,
      reason: 'confirmed',
    );
    expect(confirmed!.confirmedAt, isNotNull);
    final b = await bay('station1', 'C1', 4);
    expect(b.lockedOut, isFalse);
    expect(b.workOrderId, isNull);
  });

  test('A13 variant: "Not fixed" reopens the work order and the bay stays locked', () async {
    final wo = await runToClosed();
    final caseCubit = caseFor(wo.id);
    await waitState(caseCubit, (s) => s.workOrder?.status == WorkOrderStatus.closed, reason: 'case ready');
    expect(caseCubit.view!.canReportNotFixed, isTrue);

    await caseCubit.reportNotFixed('Still overheating');
    final reopened = await waitFor(
      workOrders.watchWorkOrder(wo.id),
      (w) => w?.status == WorkOrderStatus.reopened || w?.status == WorkOrderStatus.accepted,
      reason: 'reopened',
    );
    expect(reopened!.reopenReason, contains('Still overheating'));
    expect((await bay('station1', 'C1', 4)).lockedOut, isTrue);

    // The engineer picks the job back up.
    await waitFor(workOrders.watchWorkOrder(wo.id), (w) => w?.status == WorkOrderStatus.accepted, reason: 'accepted');
  });

  test('the Station Manager never opens a bay door', () async {
    // WO-1035 (Station1 · C2 · Bay 7) is being repaired by Anil.
    await waitFor(workOrders.watchWorkOrder('WO-1035'), (w) => w != null, reason: 'session ready');
    final r = await workOrders.openDoor('WO-1035');
    expect(r.failureOrNull, isA<ForbiddenFailure>());
    final wo = await workOrders.watchWorkOrder('WO-1035').first;
    expect(wo!.events.any((e) => e.title.startsWith('Door opened')), isFalse);
  });
}
