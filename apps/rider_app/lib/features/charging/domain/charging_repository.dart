import 'package:bms_core/bms_core.dart';

import 'charging_models.dart';

/// Plug-in charging at a station charger.
abstract interface class ChargingRepository {
  /// Starts (or resumes) a session on the station's free/connected charger.
  Future<Result<ChargingSession>> start(String stationId);

  /// Live session updates (SoC, energy, time to full).
  Stream<ChargingSession> watch(String sessionId);

  Future<Result<ChargingSession>> setMode(String sessionId, ChargingMode mode);
  Future<Result<ChargingSession>> setNotifyAtFull(String sessionId, {required bool notify});

  /// Ends the session; the cost is debited from the wallet.
  Future<Result<ChargingSession>> stop(String sessionId);
}
