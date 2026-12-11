import 'package:bms_core/bms_core.dart';
import 'package:bms_maps/bms_maps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/config/maps_config.dart';
import 'package:rider_app/core/mock/rider_mock_store.dart';
import 'package:rider_app/core/rider_tokens.dart';
import 'package:rider_app/features/stations/domain/station_models.dart';
import 'package:rider_app/features/stations/presentation/widgets/kochi_map.dart';
import 'package:rider_app/features/stations/presentation/widgets/stations_map.dart';

void main() {
  final stations = RiderMockStore(clock: FixedClock(DateTime(2026, 11, 25, 18, 12))).stations;

  Widget host(Widget child) => MaterialApp(
    theme: RiderTheme.light(),
    home: Scaffold(body: SizedBox(width: 390, height: 476, child: child)),
  );

  test('no Maps key in test builds, so the stylised map is the default', () {
    expect(riderGoogleMapsEnabled, isFalse);
  });

  test('every mock station has a real Kochi position', () {
    for (final s in stations) {
      expect(s.hasLocation, isTrue, reason: s.id);
      expect(s.lat, inInclusiveRange(9.9, 10.1), reason: s.id);
      expect(s.lng, inInclusiveRange(76.2, 76.4), reason: s.id);
    }
  });

  test('lat / lng are optional in station JSON', () {
    final base = <String, Object?>{'id': 'x', 'name': 'X', 'address': 'A', 'mapX': 1, 'mapY': 2};
    final withPos = RiderStation.fromJson({...base, 'lat': 9.99, 'lng': 76.3});
    expect((withPos.lat, withPos.lng, withPos.hasLocation), (9.99, 76.3, true));
    expect(RiderStation.fromJson(base).hasLocation, isFalse);
  });

  testWidgets('without a key StationsMap keeps the stylised Kochi map and its pin taps', (tester) async {
    RiderStation? tapped;
    await tester.pumpWidget(host(StationsMap(stations: stations, onPinTap: (s) => tapped = s)));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(KochiMap), findsOneWidget);
    expect(find.byType(BmsMap), findsNothing);
    await tester.tap(find.bySemanticsLabel(RegExp('^Kaloor Hub')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tapped?.id, 'kaloor-hub');
  });

  testWidgets('with a key StationsMap builds the shared Google map with Rider pins', (tester) async {
    // The native map view cannot run in widget tests.
    BmsMap.debugMapBuilder = (_) => const SizedBox.expand();
    addTearDown(() => BmsMap.debugMapBuilder = null);
    await tester.pumpWidget(host(StationsMap(stations: stations, useGoogleMaps: true, interactive: true)));
    expect(find.byType(KochiMap), findsNothing);
    final map = tester.widget<BmsMap>(find.byType(BmsMap));
    expect(map.initialTarget, riderDemoLocation);
    expect(map.captureGestures, isTrue);
    // Pin artwork renders asynchronously; the route draws in over 1.6 s.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    for (var i = 0; i < 110; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    final done = tester.widget<BmsMap>(find.byType(BmsMap));
    expect(done.markers.map((m) => m.id), containsAll(['rider', 'eta', ...stations.map((s) => s.id)]));
    final best = stations.firstWhere((s) => s.isBest);
    final route = done.polylines.single;
    expect(route.dashed, isFalse);
    expect(route.points, routeToStation(best));
    expect(route.points.first, riderDemoLocation);
    expect(route.points.last, LatLng(best.lat!, best.lng!));
  });
}
