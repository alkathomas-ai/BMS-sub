import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/report_fault/presentation/cubit/report_fault_cubit.dart';

import '../helpers/backend.dart';

void main() {
  late BmsMockBackend backend;
  setUp(() => backend = snehaBackend());
  tearDown(() => backend.dispose());

  ReportFaultCubit build({String? station, String? cab, int? bay}) => ReportFaultCubit(
    stations: backend,
    alerts: backend,
    issues: backend,
    initialStationId: station,
    initialCabinetId: cab,
    initialBay: bay,
  );

  blocTest<ReportFaultCubit, ReportFaultState>(
    'pre-selects the faulted bay and its fault type',
    build: build,
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final s = c.state;
      expect(s.status, ViewStatus.ready);
      expect(s.stationId, 'station1');
      expect(s.assetLabel, 'C1 · Bay 4');
      expect(s.faultType, 'Cell over-temp');
      expect(s.whereDone, isTrue);
      expect(s.whatDone, isTrue);
      expect(s.evidenceDone, isFalse);
      expect(s.stepsDone, 2);
      expect(s.priority, Priority.high, reason: 'How urgent? defaults to High (4 h)');
      expect(s.valid, isFalse, reason: 'needs a note or a photo');
      expect(s.hint, 'Add a note or a photo');
    },
  );

  blocTest<ReportFaultCubit, ReportFaultState>(
    'switching to a charger clears the fault type',
    build: build,
    act: (c) async {
      await flush();
      c.selectKind(AssetKind.charger);
    },
    verify: (c) {
      expect(c.state.kind, AssetKind.charger);
      expect(c.state.faultType, isNull);
      expect(c.state.hint, 'Pick what’s wrong');
    },
  );

  blocTest<ReportFaultCubit, ReportFaultState>(
    'submitting reports the issue and locks the bay',
    build: build,
    act: (c) async {
      await flush();
      c.togglePhoto();
      await c.submit();
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final issue = c.state.submitted!;
      expect(issue.asset.label, 'Station1 · C1 · Bay 4');
      expect(issue.faultType, 'Cell over-temperature');
      expect(issue.status, IssueStatus.open);
      final bay = backend.stationsSnapshot.firstWhere((s) => s.id == 'station1').bay('C1', 4)!;
      expect(bay.lockedOut, isTrue);
    },
  );

  test('switching cabinet clears the bay: the button asks to "Pick a bay"', () async {
    final c = build();
    addTearDown(c.close);
    await flush();
    c
      ..togglePhoto()
      ..selectCabinet('C2');
    expect(c.state.bayNumber, isNull);
    expect(c.state.whereDone, isFalse);
    expect(c.state.valid, isFalse);
    expect(c.state.hint, 'Pick a bay');
    c.selectBay(2);
    expect(c.state.assetLabel, 'C2 · Bay 2');
    expect(c.state.valid, isTrue);
  });

  blocTest<ReportFaultCubit, ReportFaultState>(
    'urgency is sent as the issue priority',
    build: build,
    act: (c) async {
      await flush();
      c
        ..selectPriority(Priority.low)
        ..notesChanged('Rattling');
      await c.submit();
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) => expect(c.state.submitted!.priority, Priority.low),
  );

  blocTest<ReportFaultCubit, ReportFaultState>(
    'honours a pre-filled bay',
    build: () => build(station: 'station1', cab: 'C2', bay: 3),
    wait: const Duration(milliseconds: 20),
    verify: (c) => expect(c.state.assetLabel, 'C2 · Bay 3'),
  );

  blocTest<ReportFaultCubit, ReportFaultState>(
    '"Other" needs a title, which becomes the issue title',
    build: build,
    act: (c) async {
      await flush();
      c
        ..selectFault('Other')
        ..togglePhoto();
      expect(c.state.valid, isFalse);
      expect(c.state.hint, 'Add a title for the fault');
      c.customTitleChanged('   ');
      expect(c.state.valid, isFalse, reason: 'blank titles do not count');
      c.customTitleChanged('  Cabinet fan noisy ');
      expect(c.state.valid, isTrue);
      await c.submit();
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) => expect(c.state.submitted!.faultType, 'Cabinet fan noisy'),
  );
}
