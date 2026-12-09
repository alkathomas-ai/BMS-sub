import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../domain/swap_machine.dart';
import '../domain/swap_models.dart';
import '../domain/swap_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `POST /rider/swaps`                       `{stationId, reservationId?}` → `SwapSession`
/// * `POST /rider/swaps/{id}/unlock`           `{method, code?}` → `SwapSession`
/// * `GET  /rider/swaps/{id}`                  → `SwapSession` (polled while checks / pack read run;
///                                              to be replaced by `users/{id}/events` over MQTT)
/// * `POST /rider/swaps/{id}/open-cabinet`     → `SwapSession`
/// * `POST /rider/swaps/{id}/returned`         → `SwapSession`
/// * `POST /rider/swaps/{id}/picked-up`        → `SwapSession`
/// * `POST /rider/swaps/{id}/complete`         → `SwapSession` (with `receipt`)
/// * `POST /rider/swaps/{id}/cancel`           → `SwapSession`
class RemoteSwapRepository implements SwapRepository {
  RemoteSwapRepository(this._api, {this.pollEvery = const Duration(seconds: 1)});
  final ApiClient _api;
  final Duration pollEvery;

  Future<Result<SwapSession>> _post(String path, [Object? body]) =>
      Result.guard(() async => SwapSession.fromJson(await _api.postJson(path, body: body)));

  Future<SwapSession> _get(String id) async => SwapSession.fromJson(await _api.getJson('/rider/swaps/$id'));

  @override
  Future<Result<SwapSession>> start({required String stationId, String? reservationId}) =>
      _post('/rider/swaps', {'stationId': stationId, 'reservationId': ?reservationId});

  @override
  Future<Result<SwapSession>> unlock(String sessionId, UnlockMethod method, {String? code}) =>
      _post('/rider/swaps/$sessionId/unlock', {'method': method.name, 'code': ?code});

  @override
  Stream<SwapSession> runChecks(String sessionId) async* {
    while (true) {
      final s = await _get(sessionId);
      yield s;
      if (s.status != SwapStatus.checking) return;
      await Future<void>.delayed(pollEvery);
    }
  }

  @override
  Future<Result<SwapSession>> openCabinet(String sessionId) => _post('/rider/swaps/$sessionId/open-cabinet');

  @override
  Future<Result<SwapSession>> confirmReturn(String sessionId) => _post('/rider/swaps/$sessionId/returned');

  @override
  Future<Result<SwapSession>> awaitPackCheck(String sessionId) => Result.guard(() async {
    while (true) {
      final s = await _get(sessionId);
      if (s.status != SwapStatus.verifyingPack || !SwapMachine.cabinetOpen(s.status)) return s;
      await Future<void>.delayed(pollEvery);
    }
  });

  @override
  Future<Result<SwapSession>> confirmPickup(String sessionId) => _post('/rider/swaps/$sessionId/picked-up');

  @override
  Future<Result<SwapSession>> complete(String sessionId) => _post('/rider/swaps/$sessionId/complete');

  @override
  Future<Result<SwapSession>> cancel(String sessionId) => _post('/rider/swaps/$sessionId/cancel');
}
