import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_app/features/stations/presentation/widgets/station_google_map.dart';
import 'package:service_app/features/stations/presentation/widgets/station_map.dart';

void main() {
  testWidgets('StationGoogleMap shows a BmsMap framed on the located stations', (tester) async {
    BmsMap? built;
    BmsMap.debugMapBuilder = (w) {
      built = w;
      return const SizedBox.expand(key: Key('fake-map'));
    };
    addTearDown(() => BmsMap.debugMapBuilder = null);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [BmsTokens.light]),
        home: const SizedBox(
          width: 360,
          height: 400,
          child: StationGoogleMap(
            interactive: true,
            sites: [
              StationMapSite(id: 'a', name: 'A', at: Offset.zero, color: Colors.green, position: LatLng(9.98, 76.30)),
              StationMapSite(id: 'b', name: 'B', at: Offset.zero, color: Colors.red, position: LatLng(10.10, 76.35)),
              StationMapSite(id: 'c', name: 'No position', at: Offset.zero, color: Colors.red),
            ],
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('fake-map')), findsOneWidget);
    expect(built!.captureGestures, isTrue);
    // Centred between the two located stations.
    expect(built!.initialTarget.latitude, closeTo(10.04, 0.001));
    expect(built!.initialTarget.longitude, closeTo(76.325, 0.001));
    expect(built!.style, contains('"featureType":"water"'));
  });
}
