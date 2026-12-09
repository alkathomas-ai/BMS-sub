import 'package:bms_core/bms_core.dart';

import 'swap_models.dart';

/// Battery swap session at a cabinet. Each command returns the updated
/// session; the backend (or mock) enforces [SwapMachine] transitions.
abstract interface class SwapRepository {
  Future<Result<SwapSession>> start({required String stationId, String? reservationId});

  /// Cabinet unlocked by QR / card / NFC / OTP → eligibility checks start.
  Future<Result<SwapSession>> unlock(String sessionId, UnlockMethod method, {String? code});

  /// Emits the session as each eligibility check resolves; completes with the
  /// session in `verified` or `locked`.
  Stream<SwapSession> runChecks(String sessionId);

  Future<Result<SwapSession>> openCabinet(String sessionId);

  /// Rider says the old pack is in the return bay → `verifyingPack`.
  Future<Result<SwapSession>> confirmReturn(String sessionId);

  /// Waits for the cabinet to read the returned pack → `pickingUp` or `packRejected`.
  Future<Result<SwapSession>> awaitPackCheck(String sessionId);

  Future<Result<SwapSession>> confirmPickup(String sessionId);

  /// Pack fitted → `completed` with a receipt.
  Future<Result<SwapSession>> complete(String sessionId);

  Future<Result<SwapSession>> cancel(String sessionId);
}
