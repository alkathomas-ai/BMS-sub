import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../domain/charging_models.dart';
import '../domain/charging_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `POST  /rider/charging-sessions`              `{stationId}` → `ChargingSession`
/// * `GET   /rider/charging-sessions/{id}`         → `ChargingSession` (polled every 10 s until MQTT is wired)
/// * `PATCH /rider/charging-sessions/{id}`         `{mode?, notifyAtFull?}`
/// * `POST  /rider/charging-sessions/{id}/stop`    → `ChargingSession`
class RemoteChargingRepository implements ChargingRepository {
  RemoteChargingRepository(this._api, {this.pollEvery = const Duration(seconds: 10)});
  final ApiClient _api;
  final Duration pollEvery;

  @override
  Future<Result<ChargingSession>> start(String stationId) => Result.guard(
    () async =>
        ChargingSession.fromJson(await _api.postJson('/rider/charging-sessions', body: {'stationId': stationId})),
  );

  @override
  Stream<ChargingSession> watch(String sessionId) async* {
    while (true) {
      final r = await Result.guard(() => _api.getJson('/rider/charging-sessions/$sessionId'));
      final j = r.valueOrNull;
      if (j != null) yield ChargingSession.fromJson(j);
      await Future<void>.delayed(pollEvery);
    }
  }

  @override
  Future<Result<ChargingSession>> setMode(String sessionId, ChargingMode mode) => Result.guard(
    () async => ChargingSession.fromJson(
      await _api.patchJson('/rider/charging-sessions/$sessionId', body: {'mode': mode.name}),
    ),
  );

  @override
  Future<Result<ChargingSession>> setNotifyAtFull(String sessionId, {required bool notify}) => Result.guard(
    () async => ChargingSession.fromJson(
      await _api.patchJson('/rider/charging-sessions/$sessionId', body: {'notifyAtFull': notify}),
    ),
  );

  @override
  Future<Result<ChargingSession>> stop(String sessionId) => Result.guard(
    () async => ChargingSession.fromJson(await _api.postJson('/rider/charging-sessions/$sessionId/stop')),
  );
}
