import 'package:bms_auth/bms_auth.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/router.dart';
import 'package:rider_app/app/routes.dart';

import '../helpers/harness.dart';

void main() {
  group('auth redirect', () {
    test('rules', () {
      expect(authRedirect(AuthStatus.unknown, Routes.home), Routes.splash);
      expect(authRedirect(AuthStatus.signedOut, Routes.wallet), Routes.welcome);
      expect(authRedirect(AuthStatus.signedOut, Routes.signIn), isNull);
      expect(authRedirect(AuthStatus.signedIn, Routes.welcome), Routes.home);
      expect(authRedirect(AuthStatus.signedIn, Routes.station('kaloor-hub')), isNull);
    });

    testWidgets('signed-out deep link lands on Welcome', (tester) async {
      final g = await tester.runAsync(() => makeDi(signedIn: false));
      addTearDown(g!.reset);
      await pumpRiderApp(tester, g, initialLocation: Routes.wallet);
      expect(currentPath(tester), Routes.welcome);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.byType(BmsNavBar), findsNothing);
    });

    testWidgets('signing out returns to Welcome', (tester) async {
      final g = await tester.runAsync(makeDi);
      addTearDown(g!.reset);
      await pumpRiderApp(tester, g, initialLocation: Routes.home);
      expect(currentPath(tester), Routes.home);
      await g<AuthCubit>().signOut();
      await settle(tester);
      expect(currentPath(tester), Routes.welcome);
    });
  });

  group('signed in', () {
    late GetIt g;
    setUp(() async => g = await makeDi());
    tearDown(() => g.reset());

    Finder tab(int i) => find.descendant(of: find.byType(BmsNavBar), matching: find.byType(InkWell)).at(i);

    testWidgets('bottom tabs switch between the five sections', (tester) async {
      await pumpRiderApp(tester, g, initialLocation: Routes.home);
      expect(find.byType(BmsNavBar), findsOneWidget);
      const expected = [Routes.stations, Routes.activity, Routes.wallet, Routes.support, Routes.home];
      const indexes = [1, 2, 3, 4, 0];
      for (var k = 0; k < indexes.length; k++) {
        await tester.tap(tab(indexes[k]));
        await settle(tester);
        expect(currentPath(tester), expected[k]);
        expect(find.byType(BmsNavBar), findsOneWidget);
      }
      expect(find.text('Wallet'), findsNothing); // label only shows on the active tab
    });

    testWidgets('nav bar is hidden on station detail', (tester) async {
      await pumpRiderApp(tester, g, initialLocation: Routes.station('kaloor-hub'));
      expect(find.text('Battery bays'), findsWidgets);
      expect(find.byType(BmsNavBar), findsNothing);
    });

    testWidgets('nav bar is hidden in the swap flow', (tester) async {
      await pumpRiderApp(tester, g, initialLocation: Routes.swapStart('kaloor-hub', from: Routes.home));
      expect(find.text('Swap your battery'), findsOneWidget);
      expect(find.byType(BmsNavBar), findsNothing);
    });
  });
}
