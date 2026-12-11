import 'package:bms_maps/bms_maps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';

import '../helpers/harness.dart';

void main() {
  late GetIt g;
  final opened = <Uri>[];
  late Future<bool> Function(Uri) original;

  setUp(() async {
    g = await makeDi();
    opened.clear();
    original = BmsDirections.launcher;
    BmsDirections.launcher = (u) async {
      opened.add(u);
      return true;
    };
  });
  tearDown(() {
    BmsDirections.launcher = original;
    g.reset();
  });

  testWidgets('Home station card: Navigate opens Google Maps directions to Kaloor Hub', (tester) async {
    await pumpRiderApp(tester, g);
    await tapVisible(tester, find.text('Navigate').first);
    await settle(tester, const Duration(milliseconds: 400));
    expect(opened, hasLength(1));
    expect(opened.single.path, '/maps/dir/');
    expect(opened.single.queryParameters['destination'], '9.9975,76.3005');
    expect(opened.single.queryParameters['travelmode'], 'two-wheeler');
  });

  testWidgets('reservation: Navigate opens directions to the held station', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.reserve('kaloor-hub'));
    await tapVisible(tester, find.text('Navigate').first);
    await settle(tester, const Duration(milliseconds: 600));
    expect(opened.single.queryParameters['destination'], '9.9975,76.3005');
  });

  testWidgets('a failed launch tells the rider', (tester) async {
    BmsDirections.launcher = (_) async => false;
    await pumpRiderApp(tester, g);
    await tapVisible(tester, find.text('Navigate').first);
    await settle(tester, const Duration(milliseconds: 400));
    expect(find.text('Couldn’t open Google Maps'), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
