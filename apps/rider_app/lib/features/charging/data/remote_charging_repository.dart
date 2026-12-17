import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../domain/charging_models.dart';
import '../domain/charging_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `GET   /rider/charging-sessions/active`         → `ChargingSession | null`
/// * `POST  /rider/charging-sessions`                `{stationId, chargerId, code?}` → `ChargingSession`
/// * `POST  /rider/charging-sessions/{id}/plug-in`   → `ChargingSession`
/// * `POST  /rider/charging-sessions/{id}/start`     → `ChargingSession`
/// * `GET   /rider/charging-sessions/{id}`           → `ChargingSession` (polled every 10 s until MQTT is wired)
/// * `PATCH /rider/charging-sessions/{id}`           `{notifyAtFull}`
/// * `POST  /rider/charging-sessions/{id}/stop`      → `ChargingSession`
/// * `POST  /rider/charging-sessions/{id}/pay`       `{method}` → `ChargingSession`
/// * `DELETE /rider/charging-sessions/{id}`          (release before charging)
class RemoteChargingRepository implements ChargingRepository {
  RemoteChargingRepository(this._api, {this.pollEvery = const Duration(seconds: 10)});
  final ApiClient _api;
  final Duration pollEvery;

  static const _base = '/rider/charging-sessions';

  Future<Result<ChargingSession>> _post(String path, [Map<String, dynamic>? body]) =>
      Result.guard(() async => ChargingSession.fromJson(await _api.postJson(path, body: body)));

  @override
  Future<Result<ChargingSession?>> active() => Result.guard(() async {
    final j = await _api.getJson('$_base/active');
    return j.isEmpty ? null : ChargingSession.fromJson(j);
  });

  @override
  Future<Result<ChargingSession>> unlock(String stationId, String chargerId, {String? code}) =>
      _post(_base, {'stationId': stationId, 'chargerId': chargerId, 'code': ?code});

  @override
  Future<Result<ChargingSession>> plugIn(String sessionId) => _post('$_base/$sessionId/plug-in');

  @override
  Future<Result<ChargingSession>> startCharging(String sessionId) => _post('$_base/$sessionId/start');

  @override
  Stream<ChargingSession> watch(String sessionId) async* {
    while (true) {
      final r = await Result.guard(() => _api.getJson('$_base/$sessionId'));
      final j = r.valueOrNull;
      if (j != null) yield ChargingSession.fromJson(j);
      await Future<void>.delayed(pollEvery);
    }
  }

  @override
  Future<Result<ChargingSession>> setNotifyAtFull(String sessionId, {required bool notify}) => Result.guard(
    () async => ChargingSession.fromJson(await _api.patchJson('$_base/$sessionId', body: {'notifyAtFull': notify})),
  );

  @override
  Future<Result<ChargingSession>> stop(String sessionId) => _post('$_base/$sessionId/stop');

  @override
  Future<Result<ChargingSession>> pay(String sessionId, ChargePayMethod method) =>
      _post('$_base/$sessionId/pay', {'method': method.name});

  @override
  Future<Result<void>> release(String sessionId) => Result.guard(() => _api.delete('$_base/$sessionId'));
}
