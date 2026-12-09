import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_network/bms_network.dart';

import 'session.dart';

/// Phone + OTP authentication. Each app passes the roles it accepts so the
/// backend can refuse e.g. a Service Engineer signing in to Station Manager.
abstract interface class AuthRepository {
  Future<Result<OtpChallenge>> requestOtp({required String phone, required Set<UserRole> allowedRoles});
  Future<Result<Session>> verifyOtp({required String phone, required String code, required Set<UserRole> allowedRoles});
  Future<Result<Session>> refresh(Session session);
  Future<void> signOut(Session session);
}

/// Thrown/returned when a number belongs to a role this app does not serve.
class RoleNotAllowedFailure extends ForbiddenFailure {
  RoleNotAllowedFailure(this.actualRole) : super('This number belongs to a ${actualRole.label} account.');
  final UserRole actualRole;
}

/// REST implementation against the proposed contract (docs/api_contracts.md):
/// `POST /auth/otp`, `POST /auth/otp/verify`, `POST /auth/refresh`, `POST /auth/logout`.
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._api);
  final ApiClient _api;

  List<String> _roles(Set<UserRole> r) => r.map((e) => e.name).toList();

  @override
  Future<Result<OtpChallenge>> requestOtp({required String phone, required Set<UserRole> allowedRoles}) =>
      Result.guard(() async {
        final j = await _api.postJson('/auth/otp', body: {'phone': phone, 'roles': _roles(allowedRoles)});
        return OtpChallenge(
          phone: phone,
          length: (j['length'] as num?)?.toInt() ?? 6,
          resendAfter: Duration(seconds: (j['resendAfterSec'] as num?)?.toInt() ?? 30),
        );
      });

  @override
  Future<Result<Session>> verifyOtp({
    required String phone,
    required String code,
    required Set<UserRole> allowedRoles,
  }) => Result.guard(() async {
    final j = await _api.postJson(
      '/auth/otp/verify',
      body: {'phone': phone, 'code': code, 'roles': _roles(allowedRoles)},
    );
    return Session.fromJson(j);
  });

  @override
  Future<Result<Session>> refresh(Session session) => Result.guard(() async {
    final j = await _api.postJson('/auth/refresh', body: {'refreshToken': session.refreshToken});
    return Session.fromJson({...j, 'user': session.user.toJson()});
  });

  @override
  Future<void> signOut(Session session) async {
    await Result.guard(() => _api.postJson('/auth/logout', body: {'refreshToken': session.refreshToken}));
  }
}
