import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/app/app.dart';
import 'package:service_app/app/router.dart';

import '../se/se_harness.dart';

void main() {
  late GetIt g;

  Future<void> pumpSignIn(WidgetTester tester) async {
    await tester.runAsync(() async => g = await bootstrap());
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ServiceApp());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await g.reset();
    });
  }

  /// Phone → Send code → OTP (mock auth has 600 ms latency per call).
  Future<void> signIn(WidgetTester tester, String phone, String code) async {
    await tester.enterText(find.byKey(const Key('sign-in-phone')), phone);
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pump(const Duration(milliseconds: 260)); // tap fires after the press is seen
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const Key('sign-in-otp')), findsOneWidget);
    await tester.enterText(
      find.descendant(of: find.byKey(const Key('sign-in-otp')), matching: find.byType(EditableText)),
      code,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('a Station Manager number is refused with the role message', (tester) async {
    await pumpSignIn(tester);
    await signIn(tester, '+91 98470 11111', '4444');
    expect(find.text('This number belongs to a Station Manager account.'), findsOneWidget);
    expect(find.text('Use another number'), findsOneWidget);
    expect(find.byType(RoleShell), findsNothing);
    await finish(tester);
  });

  testWidgets('a wrong code keeps the user on the code step', (tester) async {
    await pumpSignIn(tester);
    await signIn(tester, '+91 98470 11234', '0000');
    expect(find.text('That code is not right. Check the SMS and try again.'), findsOneWidget);
    expect(find.byType(RoleShell), findsNothing);
    await finish(tester);
  });

  testWidgets('Riya’s number and code open the engineer shell', (tester) async {
    await pumpSignIn(tester);
    await signIn(tester, '+91 98470 11234', '4821');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(RoleShell), findsOneWidget);
    expect(find.descendant(of: find.byType(RoleShell), matching: find.text('My jobs')), findsWidgets); // active tab
    await finish(tester);
  });
}
