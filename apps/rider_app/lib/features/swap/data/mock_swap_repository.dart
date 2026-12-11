import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../../account/domain/profile_models.dart';
import '../../activity/domain/activity_models.dart';
import '../../stations/domain/station_models.dart';
import '../../wallet/domain/wallet_models.dart';
import '../domain/cabinet_qr.dart';
import '../domain/swap_machine.dart';
import '../domain/swap_models.dart';
import '../domain/swap_repository.dart';

/// Simulated cabinet + swap backend. Eligibility reads the shared wallet dues,
/// completion fits the new pack, logs the swap and updates impact stats.
class MockSwapRepository implements SwapRepository {
  MockSwapRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  /// Test hook: the next returned pack reading (e.g. a wrong or hot pack).
  PackInfo? nextReturnedPackReading;

  static const co2PerSwapKg = 1.2;

  Result<SwapSession> _move(String id, SwapStatus to, [SwapSession Function(SwapSession s)? update]) {
    final s = _store.swaps[id];
    if (s == null) return const Result.err(NotFoundFailure('This swap session has ended.'));
    if (!SwapMachine.canTransition(s.status, to)) {
      return Result.err(ConflictFailure('The cabinet can’t do that right now (${s.status.name} → ${to.name}).'));
    }
    final next = (update?.call(s) ?? s).copyWith(status: to);
    _store.swaps[id] = next;
    return Result.ok(next);
  }

  @override
  Future<Result<SwapSession>> start({required String stationId, String? reservationId}) => _ctl.run('swap.start', () {
    final st = _store.stationById(stationId);
    if (st == null) return const Result.err(NotFoundFailure('We couldn’t find that station.'));
    if (!st.hasSwap || st.cabinets.isEmpty) {
      return const Result.err(ConflictFailure('This station only has chargers. Pick a swap station.'));
    }
    final rsv = _store.reservation;
    final held = rsv != null && rsv.stationId == stationId && rsv.status == ReservationStatus.active ? rsv : null;
    final returnBay = _firstBay(st, BayState.empty) ?? BayRef(st.cabinets.first.id, 1);
    final pickupBay = held != null
        ? BayRef(held.cabinetId, held.bayNumber, locationHint: _hint(st, held.cabinetId))
        : (_firstBay(st, BayState.reserved) ?? _firstBay(st, BayState.ready) ?? BayRef(st.cabinets.last.id, 1));
    final pack = _store.pack;
    final session = SwapSession(
      id: _store.nextId('swp'),
      stationId: st.id,
      stationName: st.name,
      reservationId: held?.id ?? reservationId,
      status: SwapStatus.intro,
      checks: SwapMachine.initialChecks(),
      returnBay: returnBay,
      pickupBay: pickupBay,
      returnedPack: PackInfo(id: pack.id, soc: pack.soc, healthPct: pack.healthPct, tempC: pack.tempC),
      newPack: PackInfo(id: held?.packId ?? 'PK-103', soc: held?.packSoc ?? 98, healthPct: held?.packHealth ?? 98),
      vehicleRegistration: _store.vehicles.first.registration,
    );
    _store.swaps[session.id] = session;
    return Result.ok(session);
  });

  Failure? _checkCabinetCode(SwapSession s, String code) {
    final qr = CabinetQr.parse(code);
    if (qr == null) {
      return const ValidationFailure('That isn’t a SnapGo cabinet code. Scan the QR on the cabinet screen.');
    }
    if (qr.stationId != s.stationId) {
      final other = _store.stationById(qr.stationId)?.name ?? 'another station';
      return ValidationFailure('That cabinet is at $other. Scan a cabinet at ${s.stationName}.');
    }
    final st = _store.stationById(s.stationId);
    if (st == null || !st.cabinets.any((c) => c.id == qr.cabinetId)) {
      return ValidationFailure('Cabinet ${qr.cabinetId} isn’t at ${s.stationName}.');
    }
    return null;
  }

  String _hint(RiderStation st, String cabinetId) =>
      st.cabinets.where((c) => c.id == cabinetId).firstOrNull?.locationHint ?? '';

  BayRef? _firstBay(RiderStation st, BayState state) {
    for (final c in st.cabinets) {
      for (final b in c.bays) {
        if (b.state == state) return BayRef(c.id, b.number, locationHint: c.locationHint);
      }
    }
    return null;
  }

  @override
  Future<Result<SwapSession>> unlock(String sessionId, UnlockMethod method, {String? code}) =>
      _ctl.run('swap.unlock', () {
        final s = _store.swaps[sessionId];
        if (s == null) return const Result.err(NotFoundFailure('This swap session has ended.'));
        if (method == UnlockMethod.otp && (code == null || code.length != 6)) {
          return const Result.err(ValidationFailure('Enter the 6-digit code shown on the cabinet.'));
        }
        // A scanned cabinet code must name a cabinet at this station. (No code =
        // the simulated scan used by the demo button and tests.)
        if (method == UnlockMethod.qr && code != null) {
          final bad = _checkCabinetCode(s, code);
          if (bad != null) return Result.err(bad);
        }
        // Coming back from "How it works" after a check: restart from the scan.
        if (SwapMachine.canTransition(s.status, SwapStatus.intro)) _move(sessionId, SwapStatus.intro);
        if (_store.swaps[sessionId]!.status == SwapStatus.intro) _move(sessionId, SwapStatus.scanning);
        return _move(
          sessionId,
          SwapStatus.checking,
          (s) => s.copyWith(method: method, checks: SwapMachine.initialChecks()),
        );
      });

  @override
  Stream<SwapSession> runChecks(String sessionId) async* {
    var s = _store.swaps[sessionId];
    if (s == null) throw const NotFoundFailure('This swap session has ended.');
    if (s.status == SwapStatus.locked) {
      final moved = _move(sessionId, SwapStatus.checking, (s) => s.copyWith(checks: SwapMachine.initialChecks()));
      s = moved.valueOrNull ?? s;
    }
    await _ctl.delay(0.5);
    final injected = _ctl.run<void>('swap.checks', () => const Result.ok(null));
    final fail = (await injected).failureOrNull;
    if (fail != null) throw fail;

    var checks = SwapMachine.initialChecks();
    for (var i = 0; i < checks.length; i++) {
      checks = List.of(checks)..[i] = checks[i].withStatus(CheckStatus.checking);
      s = s!.copyWith(checks: checks);
      _store.swaps[sessionId] = s;
      yield s;
      await _ctl.delay(0.6);
      final type = checks[i].type;
      final resolved = switch (type) {
        CheckType.noUnpaidDues => SwapMachine.duesCheck(_store.duesInr, BmsFormat.inr),
        CheckType.kycVerified => checks[i].withStatus(
          _store.rider.kycVerified ? CheckStatus.passed : CheckStatus.failed,
          detail: _store.rider.kycVerified ? null : 'KYC pending',
        ),
        CheckType.vehicleActive => checks[i].withStatus(
          _store.vehicles.first.active ? CheckStatus.passed : CheckStatus.failed,
        ),
        _ => checks[i].withStatus(CheckStatus.passed),
      };
      checks = List.of(checks)..[i] = resolved;
      s = s.copyWith(checks: checks, duesInr: type == CheckType.noUnpaidDues ? _store.duesInr : null);
      _store.swaps[sessionId] = s;
      if (i < checks.length - 1) yield s;
    }
    final outcome = SwapMachine.outcome(checks);
    yield _move(sessionId, outcome).valueOrNull ?? s!;
  }

  @override
  Future<Result<SwapSession>> openCabinet(String sessionId) =>
      _ctl.run('swap.open', () => _move(sessionId, SwapStatus.returning));

  @override
  Future<Result<SwapSession>> confirmReturn(String sessionId) =>
      _ctl.run('swap.return', () => _move(sessionId, SwapStatus.verifyingPack), latencyFactor: 0.5);

  @override
  Future<Result<SwapSession>> awaitPackCheck(String sessionId) => _ctl.run('swap.packCheck', () {
    final s = _store.swaps[sessionId];
    if (s == null) return const Result.err(NotFoundFailure('This swap session has ended.'));
    final reading = nextReturnedPackReading ?? s.returnedPack;
    nextReturnedPackReading = null;
    final reason = SwapMachine.packRejection(reading, expectedId: _store.pack.id);
    if (reason != null) {
      return _move(
        sessionId,
        SwapStatus.packRejected,
        (s) => s.copyWith(rejectionReason: reason, returnedPack: reading),
      );
    }
    return _move(sessionId, SwapStatus.pickingUp, (s) => s.copyWith(returnedPack: reading));
  }, latencyFactor: 3);

  @override
  Future<Result<SwapSession>> confirmPickup(String sessionId) =>
      _ctl.run('swap.pickup', () => _move(sessionId, SwapStatus.fitting));

  @override
  Future<Result<SwapSession>> complete(String sessionId) => _ctl.run('swap.complete', () {
    final s = _store.swaps[sessionId];
    if (s == null) return const Result.err(NotFoundFailure('This swap session has ended.'));
    if (!SwapMachine.canTransition(s.status, SwapStatus.completed)) {
      return const Result.err(ConflictFailure('Fit the new pack before finishing.'));
    }
    final now = _store.now;
    final reserved = s.reservationId != null;
    _store
      ..swapsThisMonth += 1
      ..totalSwaps += 1
      ..co2TotalKg += co2PerSwapKg
      ..co2ThisMonthKg += co2PerSwapKg
      ..pack = BatteryPack(
        id: s.newPack.id,
        soc: s.newPack.soc,
        rangeKm: 79,
        healthPct: s.newPack.healthPct ?? 98,
        tempC: 29,
        capacityKwh: _store.pack.capacityKwh,
        cycles: 87,
        maxCycles: 1500,
        lastSwapAt: now,
        lastSwapStation: s.stationName,
      )
      ..addTransaction(
        WalletTxn(
          id: _store.nextId('txn'),
          kind: TxnKind.batterySwap,
          title: 'Battery swap',
          place: s.stationName,
          at: now,
          amountInr: 0,
          coveredByPlan: true,
        ),
      )
      ..activity = [
        ActivityEntry(
          id: _store.nextId('act'),
          kind: ActivityKind.swap,
          stationName: s.stationName,
          at: now,
          tag: reserved ? 'reserved' : 'walk-in',
        ),
        ..._store.activity,
      ];
    final rsv = _store.reservation;
    if (rsv != null && rsv.id == s.reservationId) {
      _store.reservation = rsv.copyWith(status: ReservationStatus.fulfilled);
    }
    final receipt = SwapReceipt(
      swapId: s.id,
      stationName: s.stationName,
      cabinetRoute: '${s.returnBay.cabinetId} → ${s.pickupBay.cabinetId}',
      completedAt: now,
      returned: s.returnedPack,
      taken: s.newPack,
      vehicleName: _store.vehicles.first.model,
      registration: s.vehicleRegistration,
      planLabel: 'Monthly · included',
      amountInr: 0,
      swapsThisMonth: _store.swapsThisMonth,
      co2SavedKg: co2PerSwapKg,
      co2TotalKg: _store.co2TotalKg,
      rangeKm: 79,
    );
    final result = _move(sessionId, SwapStatus.completed, (s) => s.copyWith(receipt: receipt));
    _store.notify();
    return result;
  });

  @override
  Future<Result<SwapSession>> cancel(String sessionId) =>
      _ctl.run('swap.cancel', () => _move(sessionId, SwapStatus.cancelled), latencyFactor: 0.3);
}
