import 'package:bms_core/bms_core.dart';

import 'charging_models.dart';

/// Plug-in charging at a station charger (charge flow 13d → 13i).
abstract interface class ChargingRepository {
  /// The rider's unfinished session (unlocked, charging or unpaid), if any.
  Future<Result<ChargingSession?>> active();

  /// 13d: unlocks [chargerId] at [stationId] for the rider, from its QR or
  /// the 6-digit [code] printed under it.
  Future<Result<ChargingSession>> unlock(String stationId, String chargerId, {String? code});

  /// 13e: the cable is in; runs the connection check.
  Future<Result<ChargingSession>> plugIn(String sessionId);

  /// 13e → 13f: starts the flow of energy.
  Future<Result<ChargingSession>> startCharging(String sessionId);

  /// Live session updates (SoC, energy, time, cost).
  Stream<ChargingSession> watch(String sessionId);

  Future<Result<ChargingSession>> setNotifyAtFull(String sessionId, {required bool notify});

  /// 13f → 13g: stops charging; the session carries the final bill.
  Future<Result<ChargingSession>> stop(String sessionId);

  /// 13h: settles the bill. Wallet debits now; UPI is confirmed by the
  /// payment provider; cash is added to the rider's dues until paid.
  Future<Result<ChargingSession>> pay(String sessionId, ChargePayMethod method);

  /// Gives the charger back before charging starts.
  Future<Result<void>> release(String sessionId);
}
