import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:station_manager/app/di.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/bay_control/presentation/cubit/bay_control_cubit.dart';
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

  /// A1–A10: report → question → reply → WO → engineer → door → closed.
  Future<WorkOrder> runToClosed() async {
    // A1/A2: the faulted bay is pre-selected; add evidence and submit.
    final report = di<ReportFaultCubit>(param1: (stationId: null, cabinetId: null, bay: null, chargerId: null));
    addTearDown(report.close);
    await waitState(report, (s) => s.status == ViewStatus.ready && s.faultType != null, reason: 'report ready');
    expect(report.state.stationId, 'porter1');
    expect(report.state.assetLabel, 'C1 · Bay 4');
    expect(report.state.faultType, 'Cell over-temp');
    report
      ..notesChanged('Bay is hot to touch, fan sounds weak')
      ..togglePhoto();
    await report.submit();
    final issue = report.state.submitted;
    expect(issue, isNotNull, reason: report.state.error);
    expect(issue!.asset.label, 'Porter1 · C1 · Bay 4');
    expect((await bay('porter1', 'C1', 4)).lockedOut, isTrue, reason: 'reporting locks the bay');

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
    final requested = await waitFor(
      workOrders.watchWorkOrder(woId),
      (w) => w?.doorRequested ?? false,
      reason: 'door requested',
    );
    expect(requested!.assigneeName, 'Riya Nair');

    // A10: Sneha opens the bay door for the engineer from Bay control.
    final bayControl = di<BayControlCubit>(param1: (stationId: 'porter1', cabinetId: 'C1', bayNumber: 4));
    addTearDown(bayControl.close);
    await waitState(bayControl, (s) => s.status == ViewStatus.ready, reason: 'bay ready');
    expect(bayControl.view!.doorRequested, isTrue);
    final opened = await bayControl.openDoorForEngineer();
    expect(opened.isOk, isTrue);

    // A11/A12: repair, resolve, Service Manager approves and closes.
    final closed = await waitFor(
      workOrders.watchWorkOrder(woId),
      (w) => w?.status == WorkOrderStatus.closed,
      reason: 'closed',
    );
    expect((await bay('porter1', 'C1', 4)).lockedOut, isTrue, reason: 'closing alone keeps the bay locked');
    return closed!;
  }

  CaseCubit caseFor(String woId) {
    final c = di<CaseCubit>(param1: (issueId: null, workOrderId: woId));
    addTearDown(c.close);
    return c;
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
    final b = await bay('porter1', 'C1', 4);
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
    expect((await bay('porter1', 'C1', 4)).lockedOut, isTrue);

    // The engineer picks the job back up.
    await waitFor(workOrders.watchWorkOrder(wo.id), (w) => w?.status == WorkOrderStatus.accepted, reason: 'accepted');
  });

  test('the Station Manager cannot open the door before the engineer asks', () async {
    final bayControl = di<BayControlCubit>(param1: (stationId: 'porter1', cabinetId: 'C1', bayNumber: 4));
    addTearDown(bayControl.close);
    await waitState(bayControl, (s) => s.status == ViewStatus.ready, reason: 'bay ready');
    expect(bayControl.view!.doorRequested, isFalse);
    expect(bayControl.view!.canReport, isTrue);
  });
}
