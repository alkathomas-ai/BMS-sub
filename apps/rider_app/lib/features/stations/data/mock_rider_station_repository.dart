import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../domain/rider_station_repository.dart';
import '../domain/station_models.dart';

class MockRiderStationRepository implements RiderStationRepository {
  MockRiderStationRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  @override
  Future<Result<List<RiderStation>>> nearbyStations() => _ctl.run(
    'stations.nearby',
    () => Result.ok(List.of(_store.stations)..sort((a, b) => a.distanceKm.compareTo(b.distanceKm))),
  );

  @override
  Future<Result<RiderStation>> station(String id) => _ctl.run('stations.detail', () {
    final s = _store.stationById(id);
    return s == null ? const Result.err(NotFoundFailure('We couldn’t find that station.')) : Result.ok(s);
  });

  @override
  Future<Result<Reservation?>> activeReservation() => _ctl.run('reservations.active', () {
    final r = _store.reservation;
    if (r != null && r.status == ReservationStatus.active && r.isExpired(_store.now)) {
      _store.reservation = r.copyWith(status: ReservationStatus.noShow);
      _store.notify();
    }
    final current = _store.reservation;
    return Result.ok(current?.status == ReservationStatus.active ? current : null);
  });

  @override
  Future<Result<Reservation>> reserve(String stationId) => _ctl.run('reservations.create', () {
    final s = _store.stationById(stationId);
    if (s == null) return const Result.err(NotFoundFailure('We couldn’t find that station.'));
    final existing = _store.reservation;
    if (existing != null && existing.status == ReservationStatus.active && !existing.isExpired(_store.now)) {
      if (existing.stationId == stationId) return Result.ok(existing);
      return Result.err(
        ConflictFailure('You already hold a pack at ${existing.stationName}. Cancel it to reserve here.'),
      );
    }
    if (!s.hasSwap || s.packsReady == 0) {
      return const Result.err(ConflictFailure('No charged packs are free at this station right now.'));
    }
    final (cabinet, bay) = _pickBay(s);
    final now = _store.now;
    final r = Reservation(
      id: _store.nextId('rsv'),
      stationId: s.id,
      stationName: s.name,
      cabinetId: cabinet.id,
      bayNumber: bay.number,
      packId: bay.packId ?? 'PK-1${s.id.length}${bay.number}',
      packSoc: 98,
      packHealth: 98,
      heldAt: now,
      expiresAt: now.add(Reservation.holdLength),
    );
    _store
      ..reservation = r
      ..notify();
    return Result.ok(r);
  });

  /// Prefers the bay already earmarked for the rider (Kaloor C2 · Bay 7).
  (Cabinet, Bay) _pickBay(RiderStation s) {
    for (final c in s.cabinets) {
      for (final b in c.bays) {
        if (b.state == BayState.reserved) return (c, b);
      }
    }
    for (final c in s.cabinets) {
      for (final b in c.bays) {
        if (b.state == BayState.ready) return (c, b);
      }
    }
    return (s.cabinets.first, s.cabinets.first.bays.first);
  }

  @override
  Future<Result<void>> cancelReservation(String reservationId) => _ctl.run('reservations.cancel', () {
    final r = _store.reservation;
    if (r == null || r.id != reservationId) return const Result.err(NotFoundFailure('That hold has already ended.'));
    _store
      ..reservation = r.copyWith(status: ReservationStatus.cancelled)
      ..notify();
    return const Result.ok(null);
  });
}
