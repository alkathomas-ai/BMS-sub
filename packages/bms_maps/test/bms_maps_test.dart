import 'dart:ui';

import 'package:bms_maps/bms_maps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show Cap, InfoWindow;

void main() {
  group('BmsMapMarker', () {
    test('maps to a Google marker with id, position, anchor and info window', () {
      var taps = 0;
      final m = BmsMapMarker(
        id: 'kaloor',
        position: const LatLng(9.99, 76.30),
        anchor: const Offset(0.5, 0.5),
        title: 'Kaloor Hub',
        snippet: '6 packs ready',
        zIndex: 3,
        onTap: () => taps++,
      ).toMarker();
      expect(m.markerId.value, 'kaloor');
      expect(m.position, const LatLng(9.99, 76.30));
      expect(m.anchor, const Offset(0.5, 0.5));
      expect(m.infoWindow.title, 'Kaloor Hub');
      expect(m.infoWindow.snippet, '6 packs ready');
      expect(m.zIndexInt, 3);
      m.onTap!();
      expect(taps, 1);
    });

    test('no title means no info window and the default pin', () {
      final m = const BmsMapMarker(id: 'a', position: LatLng(0, 0)).toMarker();
      expect(m.infoWindow, InfoWindow.noText);
      expect(m.icon, BitmapDescriptor.defaultMarker);
    });
  });

  group('BmsMapPolyline', () {
    test('solid by default, dashed on request, round caps', () {
      const pts = [LatLng(0, 0), LatLng(1, 1)];
      final solid = const BmsMapPolyline(id: 'r', points: pts, color: Color(0xFFC8F560)).toPolyline();
      expect(solid.patterns, isEmpty);
      expect(solid.points, pts);
      expect(solid.startCap, Cap.roundCap);
      expect(solid.consumeTapEvents, isFalse);
      final dashed = BmsMapPolyline(
        id: 'r',
        points: pts,
        color: const Color(0xFFC8F560),
        dashed: true,
        onTap: () {},
      ).toPolyline();
      expect(dashed.patterns, isNotEmpty);
      expect(dashed.consumeTapEvents, isTrue);
    });
  });

  group('boundsOf', () {
    test('wraps every point', () {
      final b = boundsOf(const [LatLng(9.97, 76.30), LatLng(10.02, 76.28), LatLng(9.96, 76.32)]);
      expect(b.southwest, const LatLng(9.96, 76.28));
      expect(b.northeast, const LatLng(10.02, 76.32));
    });

    test('rejects an empty list', () {
      expect(() => boundsOf(const []), throwsArgumentError);
    });
  });

  test('zoomForScale: 2× is one level closer, 0.5× one level further', () {
    expect(BmsMapController.zoomForScale(14, 1), 14);
    expect(BmsMapController.zoomForScale(14, 2), closeTo(15, 1e-9));
    expect(BmsMapController.zoomForScale(14, 0.5), closeTo(13, 1e-9));
  });

  test('BmsMap converts its markers and polylines', () {
    const map = BmsMap(
      initialTarget: LatLng(0, 0),
      markers: [
        BmsMapMarker(id: 'a', position: LatLng(0, 0)),
        BmsMapMarker(id: 'b', position: LatLng(1, 1)),
      ],
      polylines: [
        BmsMapPolyline(id: 'r', points: [LatLng(0, 0), LatLng(1, 1)], color: Color(0xFF000000)),
      ],
    );
    expect(map.googleMarkers.map((m) => m.markerId.value), unorderedEquals(['a', 'b']));
    expect(map.googlePolylines.single.polylineId.value, 'r');
  });

  test('no key is configured in tests', () {
    expect(BmsMapsConfig.sharedKeyPresent, isFalse);
    expect(BmsMapsConfig.sharedKeyName, 'GOOGLE_MAPS_API_KEY');
  });

  testWidgets('BmsMarkerIcons renders app artwork at the device pixel ratio', (tester) async {
    final png = await tester.runAsync(
      () => BmsMarkerIcons.renderPng(
        const Size(20, 10),
        (canvas, size) => canvas.drawCircle(size.center(Offset.zero), 4, Paint()..color = const Color(0xFFC8F560)),
        pixelRatio: 3,
      ),
    );
    final image = await tester.runAsync(() async {
      final codec = await instantiateImageCodec(png!);
      return (await codec.getNextFrame()).image;
    });
    expect(image!.width, 60);
    expect(image.height, 30);
    image.dispose();
  });

  group('BmsDirections', () {
    test('builds a two-wheeler Google Maps directions URL to coordinates', () {
      final u = BmsDirections.uri(destination: const LatLng(9.9975, 76.3005));
      expect(u.host, 'www.google.com');
      expect(u.path, '/maps/dir/');
      expect(u.queryParameters, {'api': '1', 'destination': '9.9975,76.3005', 'travelmode': 'two-wheeler'});
    });

    test('falls back to a place query and joins waypoints', () {
      final u = BmsDirections.uri(
        query: 'Kaloor Hub, Kochi',
        waypoints: const [LatLng(1, 2), LatLng(3, 4)],
        mode: BmsTravelMode.driving,
      );
      expect(u.queryParameters['destination'], 'Kaloor Hub, Kochi');
      expect(u.queryParameters['waypoints'], '1.0,2.0|3.0,4.0');
      expect(u.queryParameters['travelmode'], 'driving');
    });

    test('open reports failure instead of throwing', () async {
      final original = BmsDirections.launcher;
      addTearDown(() => BmsDirections.launcher = original);
      Uri? opened;
      BmsDirections.launcher = (u) async {
        opened = u;
        return true;
      };
      expect(await BmsDirections.open(destination: const LatLng(1, 2)), isTrue);
      expect(opened?.queryParameters['destination'], '1.0,2.0');
      BmsDirections.launcher = (_) async => throw Exception('no activity');
      expect(await BmsDirections.open(destination: const LatLng(1, 2)), isFalse);
    });
  });
}
