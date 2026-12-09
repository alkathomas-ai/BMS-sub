import 'package:bloc_test/bloc_test.dart';
import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = MockAuthRepository(latency: Duration.zero);
  const serviceRoles = {UserRole.serviceManager, UserRole.serviceEngineer};

  group('MockAuthRepository', () {
    test('Station Manager signs in with the demo code', () async {
      final r = await repo.verifyOtp(phone: '+91 98470 66120', code: '4821', allowedRoles: {UserRole.stationManager});
      expect(r.valueOrNull?.user.role, UserRole.stationManager);
    });

    test('wrong code is a validation failure', () async {
      final r = await repo.verifyOtp(phone: '9847066120', code: '0000', allowedRoles: {UserRole.stationManager});
      expect(r.failureOrNull, isA<ValidationFailure>());
    });

    test('Service Engineer is refused by the Station Manager app', () async {
      final r = await repo.verifyOtp(phone: '+919847011234', code: '4821', allowedRoles: {UserRole.stationManager});
      final f = r.failureOrNull;
      expect(f, isA<RoleNotAllowedFailure>());
      expect(f!.message, 'This number belongs to a Service Engineer account.');
    });

    test('Service app accepts both Service Manager and Service Engineer', () async {
      final sm = await repo.verifyOtp(phone: '+919847000000', code: '4821', allowedRoles: serviceRoles);
      final se = await repo.verifyOtp(phone: '+919847011234', code: '4821', allowedRoles: serviceRoles);
      expect(sm.valueOrNull?.user.role, UserRole.serviceManager);
      expect(se.valueOrNull?.user.role, UserRole.serviceEngineer);
    });

    test('rider OTP is 6 digits', () async {
      final c = await repo.requestOtp(phone: '98470 12345', allowedRoles: {UserRole.rider});
      expect(c.valueOrNull?.length, 6);
    });
  });

  group('AccessPolicy', () {
    test('roles are separated', () {
      expect(AccessPolicy.can(UserRole.serviceManager, Permission.assignEngineer), isTrue);
      expect(AccessPolicy.can(UserRole.serviceEngineer, Permission.assignEngineer), isFalse);
      expect(AccessPolicy.can(UserRole.serviceEngineer, Permission.recordRepair), isTrue);
      expect(AccessPolicy.can(UserRole.serviceManager, Permission.recordRepair), isFalse);
      expect(AccessPolicy.can(UserRole.stationManager, Permission.createWorkOrder), isFalse);
      expect(AccessPolicy.of(UserRole.inventoryManager), isEmpty);
    });
  });

  group('OtpSignInCubit', () {
    blocTest<OtpSignInCubit, OtpSignInState>(
      'phone → code → done',
      build: () => OtpSignInCubit(repo, allowedRoles: {UserRole.stationManager}, initialPhone: '+91 98470 66120'),
      act: (c) async {
        await c.sendOtp();
        await c.verify('4821');
      },
      expect: () => [
        isA<OtpSignInState>().having((s) => s.step, 'step', OtpStep.sendingOtp),
        isA<OtpSignInState>().having((s) => s.step, 'step', OtpStep.enterCode),
        isA<OtpSignInState>().having((s) => s.step, 'step', OtpStep.verifying),
        isA<OtpSignInState>().having((s) => s.step, 'step', OtpStep.done),
      ],
    );

    blocTest<OtpSignInCubit, OtpSignInState>(
      'invalid phone shows an error without calling the backend',
      build: () => OtpSignInCubit(repo, allowedRoles: {UserRole.rider}, initialPhone: '123'),
      act: (c) => c.sendOtp(),
      expect: () => [isA<OtpSignInState>().having((s) => s.error, 'error', isNotNull)],
    );
  });

  group('AuthCubit', () {
    test('restore drops a stored session for a role the app does not accept', () async {
      final store = SessionStore(InMemorySecureStore());
      final s = (await repo.verifyOtp(phone: '+919847011234', code: '4821', allowedRoles: serviceRoles)).valueOrNull!;
      await store.write(s);
      final cubit = AuthCubit(repository: repo, store: store, allowedRoles: {UserRole.stationManager});
      await cubit.restore();
      expect(cubit.state.status, AuthStatus.signedOut);
      expect(await store.read(), isNull);
      await cubit.close();
    });

    test('restore keeps a valid session and signOut clears it', () async {
      final store = SessionStore(InMemorySecureStore());
      final s = (await repo.verifyOtp(
        phone: '+919847066120',
        code: '4821',
        allowedRoles: {UserRole.stationManager},
      )).valueOrNull!;
      await store.write(s);
      final cubit = AuthCubit(repository: repo, store: store, allowedRoles: {UserRole.stationManager});
      await cubit.restore();
      expect(cubit.state.user?.name, 'Sneha Pillai');
      expect(cubit.state.can(Permission.reportIssue), isTrue);
      await cubit.signOut();
      expect(cubit.state.status, AuthStatus.signedOut);
      expect(await store.read(), isNull);
      await cubit.close();
    });
  });
}
