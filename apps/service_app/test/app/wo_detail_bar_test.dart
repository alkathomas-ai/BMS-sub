import 'package:bms_auth/bms_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:service_app/app/app.dart';
import 'package:service_app/app/routes.dart';

import '../se/se_harness.dart';

/// Regression: the Message / Reassign / Escalate buttons once stretched to the
/// full screen height and hid the whole work order page.
void main() {
  testWidgets('work order bottom bar is short and the page is visible', (tester) async {
    late GetIt g;
    await tester.runAsync(() async {
      g = await bootstrap();
      await signInAs(g, DemoAccounts.vikram);
    });
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ServiceApp());
    await tester.pump(const Duration(milliseconds: 300));
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(Routes.smWorkOrder('WO-1039'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.text('Timeline'), findsOneWidget);
    expect(tester.getSize(find.bySemanticsLabel('Message')).height, lessThan(120));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await g.reset();
    });
  });
}
