import 'package:bms_auth/bms_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(setUpDi);
  tearDown(tearDownDi);

  Future<void> requestCode(WidgetTester tester, String phone) async {
    await pumpApp(tester);
    expect(find.text('Send OTP'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phone-input')), phone);
    await tester.tap(find.text('Send OTP'));
    await settle(tester, const Duration(seconds: 1));
    expect(find.text('Enter your code'), findsOneWidget);
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byKey(const Key('otp-input')), code);
    await settle(tester, const Duration(seconds: 1));
  }

  testWidgets('Station Manager signs in with the right code', (tester) async {
    await requestCode(tester, snehaPhone);
    expect(find.textContaining('98470 10000'), findsWidgets);
    await enterCode(tester, demoCode);
    expect(find.textContaining('Station Manager · Sneha Pillai'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(GetIt.I<AuthCubit>().state.status, AuthStatus.signedIn);
    expect(find.textContaining(', Sneha'), findsWidgets); // Home greeting
  });

  testWidgets('a wrong code shows an error and stays on Verify', (tester) async {
    await requestCode(tester, snehaPhone);
    await enterCode(tester, '1111');
    expect(find.text('That code is not right. Check the SMS and try again.'), findsOneWidget);
    expect(find.text('Enter your code'), findsOneWidget);
    expect(GetIt.I<AuthCubit>().state.status, AuthStatus.signedOut);
  });

  testWidgets('a Service Engineer number is refused', (tester) async {
    await requestCode(tester, riyaPhone);
    await enterCode(tester, riyaCode);
    expect(find.text('This app is for Station Managers only'), findsOneWidget);
    expect(find.text('This number belongs to a Service Engineer account.'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(GetIt.I<AuthCubit>().state.status, AuthStatus.signedOut);

    await tester.tap(find.text('Use another number'));
    await settle(tester);
    expect(find.text('Send OTP'), findsOneWidget);
  });

  testWidgets('an invalid phone number is rejected before sending', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('phone-input')), '12345');
    await tester.tap(find.text('Send OTP'));
    await settle(tester);
    expect(find.text('Enter a valid 10-digit phone number'), findsOneWidget);
    expect(find.text('Enter your code'), findsNothing);
  });
}
