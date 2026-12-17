import 'package:bms_shared/bms_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';

import '../helpers/harness.dart';

/// Every routed screen renders without layout or runtime errors in both themes.
void main() {
  late GetIt g;
  setUp(() async => g = await makeDi(duesInr: 455));
  tearDown(() => g.reset());

  final routes = {
    Routes.home: 'Arjun',
    Routes.stations: 'Kaloor Hub',
    Routes.activity: 'Your impact',
    Routes.wallet: 'Wallet',
    Routes.support: 'How can we help?',
    Routes.map: 'Kaloor Hub',
    Routes.station('kaloor-hub'): 'Battery bays',
    Routes.reserve('kaloor-hub'): 'Pack reserved',
    Routes.chargeStart(): 'Chargers near you',
    Routes.chargeStart(stationId: 'kaloor-hub'): 'Charge here now',
    Routes.account: 'Account',
    Routes.swapStart('kaloor-hub'): 'Swap your battery',
  };

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final e in routes.entries) {
      testWidgets('${e.key} renders (${mode.name})', (tester) async {
        await g<AppearanceCubit>().set(mode);
        await pumpRiderApp(tester, g, initialLocation: e.key);
        expect(find.text(e.value), findsWidgets);
      });
    }
  }

  testWidgets('welcome and sign-in render when signed out', (tester) async {
    final out = (await tester.runAsync(() => makeDi(signedIn: false)))!;
    addTearDown(out.reset);
    await pumpRiderApp(tester, out);
    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await settle(tester);
    expect(find.text('Phone number'.toUpperCase()), findsOneWidget);
  });
}
