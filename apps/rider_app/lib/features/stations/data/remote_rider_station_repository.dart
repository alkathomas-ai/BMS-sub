import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../../../core/json.dart';
import '../domain/rider_station_repository.dart';
import '../domain/station_models.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `GET    /rider/stations?near=me`         → `[RiderStation]`
/// * `GET    /rider/stations/{id}`            → `RiderStation` (with cabinets, bays, chargers)
/// * `GET    /rider/reservations/active`      → `Reservation | null`
/// * `POST   /rider/reservations`             `{stationId}` → `Reservation`
/// * `DELETE /rider/reservations/{id}`
class RemoteRiderStationRepository implements RiderStationRepository {
  RemoteRiderStationRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<List<RiderStation>>> nearbyStations() => Result.guard(() async {
    final list = await _api.getList('/rider/stations', query: {'near': 'me'});
    return list.cast<Json>().map(RiderStation.fromJson).toList();
  });

  @override
  Future<Result<RiderStation>> station(String id) =>
      Result.guard(() async => RiderStation.fromJson(await _api.getJson('/rider/stations/$id')));

  @override
  Future<Result<Reservation?>> activeReservation() => Result.guard(() async {
    final j = await _api.getJson('/rider/reservations/active');
    return j.isEmpty ? null : Reservation.fromJson(j);
  });

  @override
  Future<Result<Reservation>> reserve(String stationId) => Result.guard(
    () async => Reservation.fromJson(await _api.postJson('/rider/reservations', body: {'stationId': stationId})),
  );

  @override
  Future<Result<void>> cancelReservation(String reservationId) =>
      Result.guard(() => _api.delete('/rider/reservations/$reservationId'));
}
