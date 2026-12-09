import 'package:bms_core/bms_core.dart';

import 'station_models.dart';

/// Stations near the rider, live bay availability and pack holds.
abstract interface class RiderStationRepository {
  /// Stations sorted by distance; the recommended one has `isBest`.
  Future<Result<List<RiderStation>>> nearbyStations();

  Future<Result<RiderStation>> station(String id);

  /// The rider's active pack hold, if any.
  Future<Result<Reservation?>> activeReservation();

  /// Holds a charged pack at [stationId] for 15 minutes.
  Future<Result<Reservation>> reserve(String stationId);

  Future<Result<void>> cancelReservation(String reservationId);
}
