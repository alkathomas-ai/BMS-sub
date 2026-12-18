import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_app/app/router.dart';
import 'package:service_app/app/routes.dart';

AuthState _as(DemoAccount a) => AuthState.signedIn(
  Session(
    user: a.user,
    accessToken: 'a',
    refreshToken: 'r',
    expiresAt: DateTime(2030),
  ),
);

void main() {
  final vikram = _as(DemoAccounts.vikram);
  final riya = _as(DemoAccounts.riya);
  const signedOut = AuthState.signedOut();

  group('serviceRedirect', () {
    test('signed-out users always go to sign-in', () {
      for (final loc in [Routes.smHome, Routes.seJobs, Routes.smWorkOrder('WO-1042'), Routes.seJob('WO-1042'), '/']) {
        expect(serviceRedirect(signedOut, loc), Routes.signIn, reason: loc);
      }
      expect(serviceRedirect(signedOut, Routes.signIn), isNull);
    });

    test('sign-in and root land on the role home', () {
      expect(serviceRedirect(vikram, Routes.signIn), Routes.smHome);
      expect(serviceRedirect(riya, Routes.signIn), Routes.seHome);
      expect(serviceRedirect(vikram, '/'), Routes.smHome);
      expect(serviceRedirect(riya, '/'), Routes.seHome);
    });

    test('Service Manager routes are SM-only', () {
      for (final loc in [
        Routes.smHome,
        Routes.smTeam,
        Routes.smIssue('IS-0042'),
        Routes.smWorkOrder('WO-1042'),
        Routes.smVerify('WO-1042'),
        Routes.smOnboarding,
      ]) {
        expect(serviceRedirect(vikram, loc), isNull, reason: loc);
        expect(serviceRedirect(riya, loc), Routes.seHome, reason: loc);
      }
    });

    test('Service Engineer routes are SE-only', () {
      for (final loc in [
        Routes.seHome,
        Routes.seJobs,
        Routes.seHistory,
        Routes.seJob('WO-1042'),
        Routes.seRepair('WO-1042'),
      ]) {
        expect(serviceRedirect(riya, loc), isNull, reason: loc);
        expect(serviceRedirect(vikram, loc), Routes.smHome, reason: loc);
      }
    });

    test('van stock is reachable only behind SHOW_VAN_STOCK', () {
      expect(serviceRedirect(riya, Routes.seVanStock, showVanStock: false), Routes.seHome);
      expect(serviceRedirect(riya, Routes.seVanStock, showVanStock: true), isNull);
    });

    test('homeFor picks the role landing page', () {
      expect(homeFor(UserRole.serviceManager), Routes.smHome);
      expect(homeFor(UserRole.serviceEngineer), Routes.seHome);
    });
  });
}
