import 'dart:async';

import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../../wallet/domain/wallet_models.dart';
import '../domain/charging_models.dart';
import '../domain/charging_repository.dart';

/// Simulated charger backend. Each `options.chargingTick` advances a live
/// session by one minute of charging (see [advance]).
class MockChargingRepository implements ChargingRepository {
  MockChargingRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  /// Battery % per kWh delivered: the artifact's 7.8 kWh takes 42% → 96%.
  static const _socPerKwh = 7.0;

  /// The code printed under every demo charger's QR (13d "Code" tab).
  static const demoCode = '123456';

  ChargingSession? _get(String id) => _store.charging[id];

  Result<ChargingSession> _put(ChargingSession s) {
    _store.charging[s.id] = s;
    _store.notify();
    return Result.ok(s);
  }

  static const _ended = NotFoundFailure('This charging session has ended.');

  @override
  Future<Result<ChargingSession?>> active() => _ctl.run(
    'charging.active',
    () => Result.ok(_store.charging.values.where((s) => s.status != ChargingStatus.paid).firstOrNull),
  );

  @override
  Future<Result<ChargingSession>> unlock(String stationId, String chargerId, {String? code}) => _ctl.run(
    'charging.unlock',
    () {
      final busy = _store.charging.values.where((s) => s.status != ChargingStatus.paid).firstOrNull;
      if (busy != null) {
        if (busy.chargerId == chargerId) return Result.ok(busy);
        return Result.err(ConflictFailure('Finish your session on ${busy.where} first.'));
      }
      final station = _store.stationById(stationId);
      if (station == null) return const Result.err(NotFoundFailure('We couldn’t find that station.'));
      final charger = station.chargers.where((c) => c.id == chargerId).firstOrNull;
      if (charger == null) {
        return const Result.err(ValidationFailure('That charger isn’t at this station. Scan the one in front of you.'));
      }
      if (code != null && code != demoCode) {
        return const Result.err(ValidationFailure('That code doesn’t match. Check the code under the QR.'));
      }
      if (!charger.isFree) return Result.err(ConflictFailure('${charger.name} is in use. Pick a free charger.'));
      if (_store.duesInr > 0) {
        return Result.err(
          ConflictFailure('Clear ₹${_store.duesInr.round()} of dues in your wallet to start charging.'),
        );
      }
      final soc = _store.pack.soc.toDouble();
      return _put(
        ChargingSession(
          id: _store.nextId('chg'),
          stationId: station.id,
          stationName: station.name,
          chargerId: charger.id,
          chargerName: charger.name,
          connector: charger.connector,
          fast: charger.fast,
          powerKw: charger.powerKw,
          rateInr: charger.rateInr,
          startSoc: soc,
          soc: soc,
          energyKwh: 0,
          elapsed: Duration.zero,
          timeToFull: _timeToFull(soc, charger.powerKw),
          notifyAtFull: true,
          status: ChargingStatus.unlocked,
        ),
      );
    },
  );

  @override
  Future<Result<ChargingSession>> plugIn(String sessionId) => _ctl.run('charging.plugIn', () {
    final s = _get(sessionId);
    if (s == null) return const Result.err(_ended);
    if (s.status != ChargingStatus.unlocked) return Result.ok(s);
    return _put(s.copyWith(status: ChargingStatus.connected));
  });

  @override
  Future<Result<ChargingSession>> startCharging(String sessionId) => _ctl.run('charging.start', () {
    final s = _get(sessionId);
    if (s == null) return const Result.err(_ended);
    if (s.status == ChargingStatus.unlocked) {
      return const Result.err(ConflictFailure('Plug the cable into your scooter first.'));
    }
    if (s.status != ChargingStatus.connected) return Result.ok(s);
    return _put(s.copyWith(status: ChargingStatus.charging, startedAt: _store.now));
  });

  static Duration _timeToFull(double soc, double powerKw) {
    final perMin = powerKw / 60 * _socPerKwh;
    return Duration(minutes: ((100 - soc) / perMin).ceil());
  }

  static double _cost(ChargingSession s) =>
      (s.billedPerMinute ? s.elapsed.inMinutes * s.rateInr : s.energyKwh * s.rateInr).roundToDouble();

  /// Advances a live session by [minutes] of charging.
  void advance(String sessionId, {int minutes = 1}) {
    final s = _get(sessionId);
    if (s == null || s.status != ChargingStatus.charging) return;
    final kwh = s.energyKwh + s.powerKw / 60 * minutes;
    final soc = (s.startSoc + kwh * _socPerKwh).clamp(0, 100).toDouble();
    final next = s.copyWith(
      energyKwh: kwh,
      soc: soc,
      elapsed: s.elapsed + Duration(minutes: minutes),
      timeToFull: soc >= 100 ? Duration.zero : _timeToFull(soc, s.powerKw),
      status: soc >= 100 ? ChargingStatus.full : ChargingStatus.charging,
    );
    _put(next.copyWith(costInr: _cost(next)));
  }

  @override
  Stream<ChargingSession> watch(String sessionId) {
    late StreamController<ChargingSession> c;
    Timer? timer;
    StreamSubscription<void>? sub;
    void emit() {
      final s = _store.charging[sessionId];
      if (s != null && !c.isClosed) c.add(s);
    }

    c = StreamController<ChargingSession>(
      onListen: () {
        emit();
        sub = _store.changes.listen((_) => emit());
        final tick = _store.options.chargingTick;
        if (tick > Duration.zero) timer = Timer.periodic(tick, (_) => advance(sessionId));
      },
      // Don't await close(): its future only completes once a listener gets
      // the done event, and the only listener has just cancelled.
      onCancel: () async {
        timer?.cancel();
        await sub?.cancel();
        unawaited(c.close());
      },
    );
    return c.stream;
  }

  @override
  Future<Result<ChargingSession>> setNotifyAtFull(String sessionId, {required bool notify}) =>
      _ctl.run('charging.notify', () {
        final s = _get(sessionId);
        if (s == null) return const Result.err(_ended);
        return _put(s.copyWith(notifyAtFull: notify));
      });

  @override
  Future<Result<ChargingSession>> stop(String sessionId) => _ctl.run('charging.stop', () {
    final s = _get(sessionId);
    if (s == null) return const Result.err(_ended);
    if (!s.isLive) return Result.ok(s);
    return _put(s.copyWith(status: ChargingStatus.stopped, endedAt: _store.now, costInr: _cost(s)));
  });

  @override
  Future<Result<ChargingSession>> pay(String sessionId, ChargePayMethod method) => _ctl.run('charging.pay', () {
    final s = _get(sessionId);
    if (s == null) return const Result.err(_ended);
    if (s.status == ChargingStatus.paid) return Result.ok(s);
    if (s.status != ChargingStatus.stopped) return const Result.err(ConflictFailure('Stop charging before you pay.'));
    final cost = s.costInr;
    switch (method) {
      case ChargePayMethod.wallet:
        if (_store.balanceInr < cost) {
          return Result.err(
            ConflictFailure('Your wallet has ₹${_store.balanceInr.round()}. Top up or pick another way to pay.'),
          );
        }
        _store.balanceInr -= cost;
      case ChargePayMethod.upi:
        break;
      case ChargePayMethod.cash:
        _store.duesInr += cost;
    }
    if (method != ChargePayMethod.cash) {
      _store.addTransaction(
        WalletTxn(
          id: _store.nextId('txn'),
          kind: TxnKind.chargingSession,
          title: 'Charging session',
          place: s.stationName,
          at: _store.now,
          amountInr: -cost,
        ),
      );
    }
    final receipt = 'CH-${4811 + _store.charging.length}';
    return _put(s.copyWith(status: ChargingStatus.paid, paidWith: method, receiptNo: receipt));
  });

  @override
  Future<Result<void>> release(String sessionId) => _ctl.run('charging.release', () {
    final s = _get(sessionId);
    if (s != null && (s.status == ChargingStatus.unlocked || s.status == ChargingStatus.connected)) {
      _store.charging.remove(sessionId);
      _store.notify();
    }
    return const Result.ok(null);
  });
}
