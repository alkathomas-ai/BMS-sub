import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BmsMockBackend b;
  const bay4 = AssetRef(
    stationId: 'station1',
    stationName: 'Station1',
    kind: AssetKind.bay,
    cabinetId: 'C1',
    bayNumber: 4,
  );

  setUp(() {
    b = BmsMockBackend(clock: FixedClock(DateTime(2026, 12, 7, 9, 41)), latency: Duration.zero)
      ..currentUser = People.sneha;
  });
  tearDown(() => b.dispose());

  Bay bay() => b.station('station1')!.bay('C1', 4)!;

  T ok<T>(Result<T> r) => r.fold((f) => fail('Expected Ok, got ${f.message}'), (v) => v);

  test('Workflow A end to end: report → … → confirm unlocks the bay', () async {
    expect(bay().lockedOut, isFalse);
    final issue = ok(
      await b.report(
        const ReportIssueInput(
          asset: bay4,
          faultType: 'Cell over-temperature',
          priority: Priority.high,
          alertId: 'AL-901',
        ),
      ),
    );
    expect(issue.id, 'IS-0042');
    expect(issue.asset.packId, 'PK-127');
    expect(bay().lockedOut, isTrue, reason: 'A2: reporting locks the bay');

    ok(await b.askQuestion(issue.id, 'Is the cabinet fan running?', actor: People.vikram));
    ok(await b.reply(issue.id, 'Fan is silent. Photo attached.', photo: 'fan.jpg'));
    expect(b.issue(issue.id)!.status, IssueStatus.ready);

    final wo = ok(await b.convertToWorkOrder(issue.id, actor: People.vikram));
    expect(wo.id, 'WO-1042');
    expect(wo.dueAt, DateTime(2026, 12, 7, 13, 41));

    ok(await b.assign(wo.id, People.riya.id, actor: People.vikram));
    for (final step in [b.accept, b.startTravel, b.arrive]) {
      ok(await step(wo.id, actor: People.riya));
    }
    expect(
      (await b.openDoor(wo.id)).failureOrNull,
      isA<ForbiddenFailure>(),
      reason: 'the Station Manager never opens the door',
    );
    expect(
      (await b.openDoor(wo.id, actor: People.anil)).failureOrNull,
      isA<ForbiddenFailure>(),
      reason: 'only the assigned engineer',
    );
    final opened = ok(await b.openDoor(wo.id, actor: People.riya));
    expect(bay().doorOpen, isTrue);
    expect(opened.doorOpened, isTrue);
    expect(opened.events.last.title, 'Door opened on site');
    expect(opened.events.last.actorName, People.riya.name);
    expect(opened.events.last.detail, 'C1 · Bay 4 · from the Service app');
    for (final u in [People.vikram, People.sneha]) {
      b.currentUser = u;
      final n = (await b.watchNotifications().first).first;
      expect(n.title, 'C1 · Bay 4 door opened by Riya', reason: u.name);
    }
    b.currentUser = People.sneha;
    ok(await b.startRepair(wo.id, actor: People.riya));
    ok(
      await b.resolve(
        wo.id,
        const ResolveInput(
          checklistDone: [],
          photoCount: 3,
          rootCause: 'Fan failure',
          parts: ['Cabinet fan 92 mm × 1'],
        ),
        actor: People.riya,
      ),
    );
    ok(await b.approveAndClose(wo.id, ScenarioDirector.safetyChecks, actor: People.vikram));
    expect(bay().lockedOut, isTrue, reason: 'closing alone does not unlock');

    final confirmed = ok(await b.confirmResolution(wo.id));
    expect(confirmed.status, WorkOrderStatus.confirmed);
    expect(bay().lockedOut, isFalse);
    expect(bay().state, BayState.charging);
  });

  test('wrong role is refused, wrong state is a conflict', () async {
    final r = await b.assign('WO-1047', People.riya.id); // Sneha cannot assign
    expect(r.failureOrNull, isA<ForbiddenFailure>());
    final c = await b.accept('WO-1047', actor: People.riya); // unassigned, not hers
    expect(c.failureOrNull, isNotNull);
  });

  test('engineer cannot act on someone else’s job', () async {
    final r = await b.accept('WO-1045', actor: People.anil); // assigned to Riya
    expect(r.failureOrNull, isA<ForbiddenFailure>());
  });

  test('visibility: Station Manager sees her stations, engineer only own jobs', () async {
    final stations = await b.watchStations().first;
    expect(stations.map((s) => s.id).toSet(), Fixtures.snehaStations);
    b.currentUser = People.riya;
    final jobs = await b.watchWorkOrders().first;
    expect(jobs.every((w) => w.assigneeId == People.riya.id), isTrue);
    expect(jobs.map((w) => w.id), containsAll(['WO-1045', 'WO-1038', 'WO-1033']));
  });

  test('offline and injected failures surface as Err', () async {
    b.offline = true;
    expect((await b.reply('x', 'y')).failureOrNull, isA<NetworkFailure>());
    b
      ..offline = false
      ..failNext(const ServerFailure());
    expect(
      (await b.requestPacks(const PackRequestInput(stationId: 'station1', quantity: 4))).failureOrNull,
      isA<ServerFailure>(),
    );
  });

  test('resolve requires a photo', () async {
    b.currentUser = People.anil;
    final r = await b.resolve('WO-1035', const ResolveInput(checklistDone: [], photoCount: 0, rootCause: 'Other'));
    expect(r.failureOrNull, isA<ValidationFailure>());
  });

  test('notifications are per user and can be marked read', () async {
    final mine = await b.watchNotifications().first;
    expect(mine, isNotEmpty);
    await b.markAllRead();
    expect((await b.watchNotifications().first).every((n) => n.read), isTrue);
    b.currentUser = People.vikram;
    expect((await b.watchNotifications().first).any((n) => !n.read), isTrue);
  });

  test('pack request → approved → dispatched → received updates stock', () async {
    final req = ok(await b.requestPacks(const PackRequestInput(stationId: 'station1', quantity: 2)));
    expect(req.id, 'REQ-231');
    ok(await b.approveRequest(req.id));
    final sent = ok(await b.dispatchRequest(req.id));
    final before = (await b.watchStock().first).firstWhere((s) => s.stationId == 'station1').charging;
    final done = ok(await b.confirmReceived(req.id, sent.packs.map((p) => p.packId).toList()));
    expect(done.stage, TransferStage.received);
    final after = (await b.watchStock().first).firstWhere((s) => s.stationId == 'station1').charging;
    expect(after, before + 2);
  });

  test('return to service is refused while the work order is open', () async {
    final r = await b.sendCommand(
      type: CommandType.returnToService,
      stationId: 'station1',
      cabinetId: 'C2',
      bayNumber: 6,
    );
    expect(r.failureOrNull, isA<ConflictFailure>());
  });
}
