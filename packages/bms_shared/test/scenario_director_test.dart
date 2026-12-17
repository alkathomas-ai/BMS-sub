import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _settle() async {
  for (var i = 0; i < 60; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  const bay4 = AssetRef(
    stationId: 'station1',
    stationName: 'Station1',
    kind: AssetKind.bay,
    cabinetId: 'C1',
    bayNumber: 4,
  );

  test('Station app: director plays Vikram and Riya; Riya opens the door herself', () async {
    final b = BmsMockBackend(clock: FixedClock(DateTime(2026, 12, 7, 9, 41)), latency: Duration.zero)
      ..currentUser = People.sneha;
    final d = ScenarioDirector(b, ScenarioApp.stationManager, pace: 0)..start();
    final issue = (await b.report(
      const ReportIssueInput(asset: bay4, faultType: 'Cell over-temperature', priority: Priority.high),
    )).valueOrNull!;
    await _settle();
    expect(b.issue(issue.id)!.status, IssueStatus.asked);

    await b.reply(issue.id, 'Fan is silent. Photo attached.');
    await _settle();
    final wo = b.workOrder('WO-1042')!;
    expect(wo.assigneeId, People.riya.id);
    expect(wo.status, WorkOrderStatus.closed, reason: 'nobody waits for the Station Manager to open the door');
    expect(wo.events.firstWhere((e) => e.title == 'Door opened on site').actorName, People.riya.name);
    final notes = await b.watchNotifications().first;
    expect(notes.map((n) => n.title), contains('C1 · Bay 4 door opened by Riya'));

    await b.confirmResolution('WO-1042');
    expect(b.station('station1')!.bay('C1', 4)!.lockedOut, isFalse);
    await d.stop();
    await b.dispose();
  });

  test('Service app: Sneha answers and confirms; other engineers self-progress', () async {
    final b = BmsMockBackend(
      clock: FixedClock(DateTime(2026, 12, 7, 9, 41)),
      latency: Duration.zero,
      stage: SeedStage.issueReported,
    )..currentUser = People.vikram;
    final d = ScenarioDirector(b, ScenarioApp.service, pace: 0)..start();
    await b.askQuestion('IS-0042', 'Is the cabinet fan running?');
    await _settle();
    expect(b.issue('IS-0042')!.status, IssueStatus.ready);

    await b.convertToWorkOrder('IS-0042');
    await b.assign('WO-1042', People.riya.id);
    await _settle();
    expect(
      b.workOrder('WO-1042')!.status,
      WorkOrderStatus.assigned,
      reason: 'Riya is a real demo login; nobody plays her',
    );

    await b.assign('WO-1047', 'u-joseph');
    await _settle();
    expect(b.workOrder('WO-1047')!.status, WorkOrderStatus.resolved);
    await b.approveAndClose('WO-1047', ScenarioDirector.safetyChecks);
    await _settle();
    expect(
      b.workOrder('WO-1047')!.status,
      WorkOrderStatus.closed,
      reason: 'Station12 is not Sneha’s, so nobody confirms',
    );
    await d.stop();
    await b.dispose();
  });
}
