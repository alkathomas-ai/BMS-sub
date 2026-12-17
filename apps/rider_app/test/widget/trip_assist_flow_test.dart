import 'package:bms_maps/bms_maps.dart';
import 'package:flutter/material.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';
import 'package:rider_app/features/assist/presentation/pages/assist_home_page.dart';

import '../helpers/harness.dart';

/// Plan a trip (plan → route → ready) and road assistance (home → request →
/// track) on the mock backend.
void main() {
  late GetIt g;
  tearDown(() => g.reset());

  testWidgets('home: Plan trip replaces Stations and opens the planner', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    await pumpRiderApp(tester, g, initialLocation: Routes.home);
    expect(find.text('Plan trip'), findsOneWidget);
    await tapVisible(tester, find.text('Plan trip'));
    expect(currentPath(tester), Routes.trip);
    expect(find.text('Plan a trip'), findsOneWidget);
  });

  testWidgets('plan a trip: needs a swap, hold a pack, start ride opens Google Maps', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    final opened = <Uri>[];
    BmsDirections.launcher = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => BmsDirections.launcher = (uri) async => false);
    await pumpRiderApp(tester, g, initialLocation: Routes.tripStart(from: Routes.home));

    expect(find.text('You need 1 swap on the way'), findsOneWidget);
    await tapVisible(tester, find.text('Aluva Metro'));
    expect(find.text('Your charge covers this trip'), findsOneWidget);
    await tapVisible(tester, find.text('Thrissur Round').last);
    await tapVisible(tester, find.text('Check route and stations'));

    expect(currentPath(tester), Routes.tripRoute);
    expect(find.text('1 swap needed'), findsOneWidget);
    expect(find.textContaining('Hold a pack at'), findsOneWidget);
    await tapVisible(tester, find.textContaining('Hold a pack at'));

    expect(currentPath(tester), Routes.tripReady);
    expect(find.text('Trip ready'), findsOneWidget);
    expect(find.text('Pack held for you'.toUpperCase()), findsOneWidget);
    await tapVisible(tester, find.text('Start ride'));
    expect(opened.single.host, 'www.google.com');
    expect(opened.single.queryParameters['waypoints'], isNotEmpty);
    expect(currentPath(tester), Routes.home);
  });

  testWidgets('support has road assistance; request help and track it', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    await pumpRiderApp(tester, g, initialLocation: Routes.support);
    await tapVisible(tester, find.text('Road assistance'));

    expect(currentPath(tester), Routes.assist);
    final dialed = <Uri>[];
    assistLauncher = (uri) async {
      dialed.add(uri);
      return true;
    };
    await tapVisible(tester, find.text('Battery ran out'));
    expect(currentPath(tester), Routes.assistRequest);
    expect(find.text('Bring me a charged pack'), findsOneWidget);
    expect(find.text('Your current location'), findsOneWidget);
    await tapVisible(tester, find.text('Edit'));
    expect(find.text('Where are you?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Next to the petrol pump');
    await tapVisible(tester, find.text('Confirm location'));
    expect(currentPath(tester), Routes.assistRequest);
    expect(find.text('Next to the petrol pump'), findsOneWidget);
    await tapVisible(tester, find.textContaining('Request help'));

    expect(currentPath(tester), Routes.assistTrack);
    expect(find.text('Joseph Mathew'), findsOneWidget);
    await tapVisible(tester, find.text('Cancel request'));
    expect(currentPath(tester), Routes.assist);
    expect(dialed, isEmpty);
  });
}
