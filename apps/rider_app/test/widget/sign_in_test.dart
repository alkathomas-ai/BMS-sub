import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';

import '../helpers/harness.dart';

void main() {
  late GetIt g;
  setUp(() async => g = await makeDi(signedIn: false));
  tearDown(() => g.reset());

  Future<void> requestCode(WidgetTester tester, String phone) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.signIn);
    await tester.enterText(find.byType(TextField).first, phone);
    await tester.pump();
    await tapVisible(tester, find.text('Send code'));
    expect(find.byType(BmsOtpField), findsOneWidget);
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.descendant(of: find.byType(BmsOtpField), matching: find.byType(TextField)), code);
    await settle(tester);
  }

  testWidgets('rider signs in with the 6-digit code and lands on Home', (tester) async {
    await requestCode(tester, arjunPhone);
    expect(find.textContaining('Resend in'), findsOneWidget);
    expect(tester.widget<BmsOtpField>(find.byType(BmsOtpField)).length, 6);
    await enterCode(tester, arjunCode);
    if (find.text('Verify & continue').evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Verify & continue'));
    }
    await settle(tester);
    expect(g<AuthCubit>().state.status, AuthStatus.signedIn);
    expect(g<AuthCubit>().state.session!.user.role, UserRole.rider);
    expect(find.byType(BmsNavBar), findsOneWidget);
    expect(find.textContaining('Arjun'), findsWidgets);
  });

  testWidgets('a wrong code shows an error and keeps the rider signed out', (tester) async {
    await requestCode(tester, arjunPhone);
    await enterCode(tester, '111111');
    if (find.text('Verify & continue').evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Verify & continue'));
    }
    await settle(tester);
    expect(find.textContaining('That code is not right'), findsOneWidget);
    expect(g<AuthCubit>().state.status, isNot(AuthStatus.signedIn));
  });

  testWidgets('staff numbers are refused with a rider-only message', (tester) async {
    await requestCode(tester, snehaPhone);
    await enterCode(tester, staffCode);
    if (find.text('Verify & continue').evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Verify & continue'));
    }
    await settle(tester);
    expect(find.text('This app is for SnapGo riders'), findsOneWidget);
    expect(g<AuthCubit>().state.status, isNot(AuthStatus.signedIn));

    await tapVisible(tester, find.text('Use another number'));
    expect(find.text('This app is for SnapGo riders'), findsNothing);
    expect(find.text('Send code'), findsOneWidget);
  });
}
