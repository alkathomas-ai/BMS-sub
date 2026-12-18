import 'package:bms_auth/bms_auth.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:service_app/app/app.dart';
import 'package:service_app/app/routes.dart';

import '../se/se_harness.dart';

/// Renders every screen of each role on a small phone (360 × 740 dp) and
/// fails on any layout exception (overflow etc.) — the test framework reports
/// each one with the widget that caused it.
void main() {
  Future<void> visitAll(
    WidgetTester tester,
    DemoAccount account,
    List<String> routes, {
    double textScale = 1,
    bool dark = false,
  }) async {
    late GetIt g;
    await tester.runAsync(() async {
      g = await bootstrap();
      await signInAs(g, account);
      if (dark) await g<AppearanceCubit>().set(ThemeMode.dark);
    });
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view
      ..physicalSize = const Size(1080, 2220)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ServiceApp(showVanStock: true));
    await tester.pump(const Duration(milliseconds: 100));
    final router = GoRouter.of(tester.element(find.byType(Navigator).first));
    for (final r in routes) {
      router.go(r);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(
        Uri.decodeFull(router.routerDelegate.currentConfiguration.uri.toString()),
        r,
        reason: 'redirected away from $r',
      );
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await g.reset();
    });
  }

  final smRoutes = [
    Routes.smHome,
    Routes.smStations,
    Routes.smWorkOrders,
    Routes.smWorkOrdersFiltered('To verify'),
    Routes.smTeam,
    Routes.smAccount,
    Routes.smNotifications,
    // Full-screen routes go last: `go` from one back into a tab trips a go_router shell-key assert in tests.
    Routes.smStation('station1'),
    Routes.smNewWorkOrder,
    Routes.smIssue('IS-0042'),
    Routes.smWorkOrder('WO-1039'),
    Routes.smAssign('WO-1039'),
    Routes.smVerify('WO-1037'),
    Routes.smCreated('WO-1039'),
    Routes.smOnboarding,
    Routes.smOnboardingAssign,
  ];

  final seRoutes = [
    Routes.seHome,
    Routes.seJobs,
    Routes.seVanStock,
    Routes.seHistory,
    Routes.seAccount,
    Routes.seJob('WO-1045'),
    Routes.seRepair('WO-1045'),
    Routes.seNotifications,
    Routes.seInspect,
    Routes.seSiteVisit,
    Routes.seInstall,
  ];

  testWidgets('every Service Manager screen lays out on a small phone', (tester) async {
    await visitAll(tester, DemoAccounts.vikram, smRoutes);
  });

  testWidgets('every Service Engineer screen lays out on a small phone', (tester) async {
    await visitAll(tester, DemoAccounts.riya, seRoutes);
  });

  testWidgets('Service Manager screens survive 130 % text in dark mode', (tester) async {
    await visitAll(tester, DemoAccounts.vikram, smRoutes, textScale: 1.3, dark: true);
  });

  testWidgets('Service Engineer screens survive 130 % text in dark mode', (tester) async {
    await visitAll(tester, DemoAccounts.riya, seRoutes, textScale: 1.3, dark: true);
  });
}
