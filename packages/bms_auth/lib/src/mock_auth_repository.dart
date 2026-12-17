import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';

import 'auth_repository.dart';
import 'session.dart';

/// Demo account used by the mock auth repository.
class DemoAccount {
  const DemoAccount(this.user, this.code);
  final AppUser user;

  /// OTP accepted for this account (length defines the OTP length).
  final String code;
}

/// Demo directory matching the people in the BMS design artifacts.
abstract final class DemoAccounts {
  static const sneha = DemoAccount(
    AppUser(
      id: 'u-sneha',
      name: 'Sneha Pillai',
      phone: '+919847010000',
      role: UserRole.stationManager,
      organisation: 'GreenMile Fleet',
    ),
    '1234',
  );
  static const vikram = DemoAccount(
    AppUser(
      id: 'u-vikram',
      name: 'Vikram Krishnan',
      phone: '+919847020001',
      role: UserRole.serviceManager,
      organisation: 'ICE Service',
      region: 'Kochi',
    ),
    '4821',
  );
  static const riya = DemoAccount(
    AppUser(
      id: 'u-riya',
      name: 'Riya Nair',
      phone: '+919847020002',
      role: UserRole.serviceEngineer,
      organisation: 'ICE Service',
      region: 'Kochi',
    ),
    '4821',
  );
  static const arjun = DemoAccount(
    AppUser(id: 'u-arjun', name: 'Arjun Kumar', phone: '+919847012345', role: UserRole.rider),
    '123456',
  );

  static const all = [sneha, vikram, riya, arjun];
}

/// In-memory auth that simulates latency, wrong codes and role refusal.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    List<DemoAccount> accounts = DemoAccounts.all,
    this.latency = const Duration(milliseconds: 600),
    Clock clock = const SystemClock(),
  }) : _accounts = {for (final a in accounts) _normalise(a.user.phone): a},
       _clock = clock;

  final Map<String, DemoAccount> _accounts;
  final Duration latency;
  final Clock _clock;

  static String _normalise(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 ? '91$digits' : digits;
  }

  Future<void> _delay() => Future<void>.delayed(latency);

  Result<DemoAccount> _lookup(String phone, Set<UserRole> allowed) {
    final acc = _accounts[_normalise(phone)];
    if (acc == null) return const Result.err(NotFoundFailure('We couldn’t find an account for this number.'));
    if (!allowed.contains(acc.user.role)) return Result.err(RoleNotAllowedFailure(acc.user.role));
    return Result.ok(acc);
  }

  @override
  Future<Result<OtpChallenge>> requestOtp({required String phone, required Set<UserRole> allowedRoles}) async {
    await _delay();
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return const Result.err(ValidationFailure('Enter a valid 10-digit phone number.'));
    // Role is checked after the OTP step (designs show refusal on Verify OTP),
    // so only unknown numbers fail here.
    final acc = _accounts[_normalise(phone)];
    if (acc == null) return const Result.err(NotFoundFailure('We couldn’t find an account for this number.'));
    return Result.ok(
      OtpChallenge(
        phone: acc.user.phone,
        length: acc.code.length,
        resendAfter: const Duration(seconds: 24),
        demoCode: acc.code,
      ),
    );
  }

  @override
  Future<Result<Session>> verifyOtp({
    required String phone,
    required String code,
    required Set<UserRole> allowedRoles,
  }) async {
    await _delay();
    final acc = _accounts[_normalise(phone)];
    if (acc == null) return const Result.err(NotFoundFailure('We couldn’t find an account for this number.'));
    if (code != acc.code) {
      return const Result.err(ValidationFailure('That code is not right. Check the SMS and try again.'));
    }
    return _lookup(phone, allowedRoles).map(_issue);
  }

  Session _issue(DemoAccount acc) {
    final now = _clock.now();
    return Session(
      user: acc.user,
      accessToken: 'mock-access-${acc.user.id}-${now.millisecondsSinceEpoch}',
      refreshToken: 'mock-refresh-${acc.user.id}',
      expiresAt: now.add(const Duration(hours: 12)),
    );
  }

  @override
  Future<Result<Session>> refresh(Session session) async {
    await _delay();
    final acc = _accounts[_normalise(session.user.phone)];
    return acc == null ? const Result.err(UnauthorizedFailure()) : Result.ok(_issue(acc));
  }

  @override
  Future<void> signOut(Session session) => _delay();
}
