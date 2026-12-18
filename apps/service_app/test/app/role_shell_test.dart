import 'package:bms_auth/bms_auth.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:service_app/app/app.dart';
import 'package:service_app/app/router.dart';
import 'package:service_app/app/routes.dart';

import '../se/se_harness.dart';

/// Widget-level guard tests: the real router + shells, mock backend.
void main() {
  late GetIt g;

  Future<void> boot(WidgetTester tester, DemoAccount? account) async {
    await tester.runAsync(() async {
      g = await bootstrap();
      if (account != null) await signInAs(g, account);
    });
  }

  Future<void> pumpApp(WidgetTester tester, {required String at, bool showVanStock = false}) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ServiceApp(initialLocation: at, showVanStock: showVanStock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await g.reset();
    });
  }

  String location(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(RoleShell))).routerDelegate.currentConfiguration.uri.path;

  // The pill nav only prints the active label; every tab carries it as semantics.
  Finder navLabel(String label) => find.descendant(
    of: find.byType(BmsNavBar),
    matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
  );

  testWidgets('a Service Manager gets the SM shell (Home / Orders / Stations / Team / Account)', (tester) async {
    await boot(tester, DemoAccounts.vikram);
    await pumpApp(tester, at: Routes.signIn);
    expect(location(tester), Routes.smHome);
    for (final l in ['Home', 'Orders', 'Stations', 'Team', 'Account']) {
      expect(navLabel(l), findsWidgets, reason: l);
    }
    expect(navLabel('My jobs'), findsNothing);
    await finish(tester);
  });

  testWidgets('a Service Engineer gets the SE shell (Home / Works / History / Account); Van only behind the flag', (
    tester,
  ) async {
    await boot(tester, DemoAccounts.riya);
    await pumpApp(tester, at: Routes.signIn);
    expect(location(tester), Routes.seHome);
    for (final l in ['Home', 'Works', 'History', 'Account']) {
      expect(navLabel(l), findsWidgets, reason: l);
    }
    expect(navLabel('Van'), findsNothing);
    expect(navLabel('Team'), findsNothing);
    await finish(tester);
  });

  testWidgets('SHOW_VAN_STOCK adds the Van tab', (tester) async {
    await boot(tester, DemoAccounts.riya);
    await pumpApp(tester, at: Routes.seJobs, showVanStock: true);
    expect(navLabel('Van'), findsWidgets);
    await finish(tester);
  });

  testWidgets('deep link to an SE job as a Service Manager redirects to SM Home', (tester) async {
    await boot(tester, DemoAccounts.vikram);
    await pumpApp(tester, at: Routes.seJob('WO-1045'));
    expect(location(tester), Routes.smHome);
    await finish(tester);
  });

  testWidgets('deep link to an SM work order as a Service Engineer redirects to SE Home', (tester) async {
    await boot(tester, DemoAccounts.riya);
    await pumpApp(tester, at: Routes.smWorkOrder('WO-1042'));
    expect(location(tester), Routes.seHome);
    await finish(tester);
  });

  testWidgets('signed out, any deep link shows Sign in; signing out from a shell returns there', (tester) async {
    await boot(tester, null);
    await pumpApp(tester, at: Routes.smWorkOrder('WO-1042'));
    expect(find.byKey(const Key('sign-in-phone')), findsOneWidget);
    await finish(tester);

    await boot(tester, DemoAccounts.vikram);
    await pumpApp(tester, at: Routes.smHome);
    expect(find.byType(RoleShell), findsOneWidget);
    await tester.runAsync(() => g<AuthCubit>().signOut());
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('sign-in-phone')), findsOneWidget);
    await finish(tester);
  });
}
