import 'package:bms_auth/bms_auth.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/app/router.dart';
import 'package:station_manager/app/routes.dart';

import '../helpers/test_app.dart';

void main() {
  group('stationRedirect', () {
    test('unknown session goes to splash', () {
      expect(stationRedirect(AuthStatus.unknown, Routes.stations), Routes.splash);
      expect(stationRedirect(AuthStatus.unknown, Routes.splash), isNull);
    });

    test('signed out goes to sign-in, auth routes stay', () {
      expect(stationRedirect(AuthStatus.signedOut, Routes.stations), Routes.signIn);
      expect(stationRedirect(AuthStatus.signedOut, '/work-orders/WO-1042'), Routes.signIn);
      expect(stationRedirect(AuthStatus.signedOut, Routes.signIn), isNull);
      expect(stationRedirect(AuthStatus.signedOut, Routes.verify), isNull);
    });

    test('signed in on an auth route goes home', () {
      expect(stationRedirect(AuthStatus.signedIn, Routes.signIn), Routes.home);
      expect(stationRedirect(AuthStatus.signedIn, Routes.splash), Routes.home);
      expect(stationRedirect(AuthStatus.signedIn, '/'), Routes.home);
      expect(stationRedirect(AuthStatus.signedIn, Routes.alerts), isNull);
    });
  });

  group('app navigation', () {
    setUp(setUpDi);
    tearDown(tearDownDi);

    testWidgets('redirects to sign-in when signed out', (tester) async {
      await pumpApp(tester, initialLocation: Routes.alerts);
      expect(find.text('Send OTP'), findsOneWidget);
      expect(find.byType(BmsNavBar), findsNothing);
    });

    testWidgets('tabs switch between the five roots', (tester) async {
      await signInSneha();
      await pumpApp(tester, initialLocation: Routes.home);
      expect(find.byType(BmsNavBar), findsOneWidget);
      expect(find.textContaining(', Sneha'), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Stations').last);
      await settle(tester);
      expect(find.text('My stations'), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Alerts').last);
      await settle(tester);
      expect(find.textContaining('Open alerts'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Inventory').last);
      await settle(tester);
      expect(find.text('Stock at your stations'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Account').last);
      await settle(tester);
      expect(find.text('Notify me about'), findsOneWidget);
      expect(find.text('Sneha Pillai'), findsOneWidget);
    });

    testWidgets('nav bar is hidden on detail screens', (tester) async {
      await signInSneha();
      await pumpApp(tester);
      expect(find.byType(BmsNavBar), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(RegExp(r'^Station1, ')));
      await settle(tester);
      expect(find.byType(BmsNavBar), findsNothing);
      expect(find.bySemanticsLabel('Back to stations'), findsWidgets);
    });

    testWidgets('signing out returns to sign-in', (tester) async {
      await signInSneha();
      await pumpApp(tester, initialLocation: Routes.account);
      await tester.scrollUntilVisible(find.text('Sign out'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Sign out'));
      await settle(tester);
      await tester.tap(find.text('Sign out').last);
      await settle(tester, const Duration(milliseconds: 1500));
      expect(find.text('Send OTP'), findsOneWidget);
      expect(find.byType(BmsNavBar), findsNothing);
    });
  });
}
