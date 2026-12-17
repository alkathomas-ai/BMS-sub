import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/stations/domain/station_health.dart';
import 'package:station_manager/features/stations/presentation/cubit/stations_cubit.dart';

import '../helpers/backend.dart';

class _MockStations extends Mock implements StationRepository {}

class _MockAlerts extends Mock implements AlertRepository {}

void main() {
  late BmsMockBackend backend;
  setUp(() => backend = snehaBackend());
  tearDown(() => backend.dispose());

  blocTest<StationsCubit, StationsState>(
    'loads Sneha’s stations and the open alerts',
    build: () => StationsCubit(backend, backend),
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final s = c.state;
      expect(s.status, ViewStatus.ready);
      expect(s.stations.map((x) => x.id), containsAll(['station1', 'station2', 'station3', 'station5']));
      expect(s.alerts, isNotEmpty);
      expect(s.alerts.every((a) => !a.resolved), isTrue);
      expect(s.stationNames['station1'], 'Station1');
    },
  );

  test('fleet KPIs count online stations only', () async {
    final c = StationsCubit(backend, backend);
    addTearDown(c.close);
    await flush();
    final online = c.state.stations.where((s) => s.isOnline);
    final kpis = FleetKpis.of(c.state.stations);
    expect(kpis.ready, online.fold<int>(0, (a, s) => a + s.ready));
    expect(StationHealth.of(c.state.stations.firstWhere((s) => s.id == 'station5')), StationHealth.offline);
    expect(StationHealth.of(c.state.stations.firstWhere((s) => s.id == 'station1')), StationHealth.faults);
  });

  test('filters really filter, and search matches name or area', () async {
    final c = StationsCubit(backend, backend);
    addTearDown(c.close);
    await flush();
    final all = c.state.stations;
    expect(c.state.visible, all);

    c.setFilter(StationFilter.offline);
    expect(c.state.visible.map((s) => s.id), ['station5']);
    expect(c.state.countFor(StationFilter.offline), 1);

    c.setFilter(StationFilter.faults);
    expect(c.state.visible, isNotEmpty);
    expect(c.state.visible.every((s) => s.isOnline && s.faulted > 0), isTrue);
    expect(c.state.visible.map((s) => s.id), contains('station1'));

    // Low = online with fewer than a quarter of the bays ready.
    c.setFilter(StationFilter.low);
    expect(c.state.visible.every((s) => s.isOnline && s.ready * 4 < s.bays.length), isTrue);
    expect(c.state.visible.length, all.where(StationHealth.isLowStock).length);

    c
      ..setFilter(StationFilter.all)
      ..setQuery('station1');
    expect(c.state.visible.map((s) => s.id), ['station1']);
    final area = all.first.area.split(' · ').first.toUpperCase();
    c.setQuery(area);
    expect(c.state.visible, contains(all.first));
    c.setQuery('no such station');
    expect(c.state.visible, isEmpty);
  });

  test('fleet KPIs count offline stations', () async {
    final c = StationsCubit(backend, backend);
    addTearDown(c.close);
    await flush();
    expect(FleetKpis.of(c.state.stations).offline, c.state.stations.where((s) => !s.isOnline).length);
  });

  group('errors', () {
    late _MockStations stations;
    late _MockAlerts alerts;
    setUp(() {
      stations = _MockStations();
      alerts = _MockAlerts();
      when(() => alerts.watchAlerts()).thenAnswer((_) => Stream.value(const <Alert>[]));
    });

    blocTest<StationsCubit, StationsState>(
      'shows an error, then recovers on retry',
      setUp: () {
        var calls = 0;
        when(() => stations.watchStations()).thenAnswer(
          (_) => calls++ == 0 ? Stream<List<Station>>.error(Exception('down')) : Stream.value(const <Station>[]),
        );
      },
      build: () => StationsCubit(stations, alerts),
      act: (c) async {
        await flush();
        expect(c.state.status, ViewStatus.error);
        c.retry();
      },
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        expect(c.state.status, ViewStatus.ready);
        expect(c.state.stations, isEmpty);
      },
    );
  });
}
