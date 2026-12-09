import 'dart:async';

import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../../wallet/domain/wallet_models.dart';
import '../domain/charging_models.dart';
import '../domain/charging_repository.dart';

/// Simulated plug-in session: SoC rises every `options.chargingTick`.
class MockChargingRepository implements ChargingRepository {
  MockChargingRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  static const _ratePerKwh = 40.0;

  @override
  Future<Result<ChargingSession>> start(String stationId) => _ctl.run('charging.start', () {
    final existing = _store.charging.values.where((c) => c.status == ChargingStatus.charging).firstOrNull;
    if (existing != null) return Result.ok(existing);
    final s = _store.stationById(stationId);
    if (s == null) return const Result.err(NotFoundFailure('We couldn’t find that station.'));
    if (s.chargers.isEmpty) return const Result.err(ConflictFailure('This station has no chargers.'));
    // The artifacts show the rider on Charger 2 (AC, Type 2) at Kaloor Hub.
    final charger = s.chargers.where((c) => !c.fast).firstOrNull ?? s.chargers.first;
    final session = ChargingSession(
      id: _store.nextId('chg'),
      stationId: s.id,
      stationName: s.name,
      chargerName: charger.name,
      connector: charger.connector,
      mode: ChargingMode.normal,
      soc: _store.pack.soc.toDouble(),
      energyAddedKwh: 1.2,
      timeToFull: _timeToFull(_store.pack.soc.toDouble(), ChargingMode.normal),
      rangeAtFullKm: 79,
      notifyAtFull: true,
      status: ChargingStatus.charging,
    );
    _store.charging[session.id] = session;
    return Result.ok(session);
  });

  Duration _timeToFull(double soc, ChargingMode mode) {
    final kwh = (100 - soc) / 100 * _store.pack.capacityKwh;
    // Normal AC charging tapers; tuned to the artifact's "1h 40m" at 68%.
    final hours = mode == ChargingMode.normal ? kwh / 0.46 : kwh / 2.2;
    return Duration(minutes: (hours * 60).round());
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
        if (tick > Duration.zero) timer = Timer.periodic(tick, (_) => _advance(sessionId));
      },
      onCancel: () async {
        timer?.cancel();
        await sub?.cancel();
        await c.close();
      },
    );
    return c.stream;
  }

  void _advance(String id) {
    final s = _store.charging[id];
    if (s == null || s.status != ChargingStatus.charging) return;
    final step = s.mode == ChargingMode.fast ? 2.0 : 0.5;
    final soc = (s.soc + step).clamp(0, 100).toDouble();
    final kwh = s.energyAddedKwh + step / 100 * _store.pack.capacityKwh;
    _store.charging[id] = s.copyWith(
      soc: soc,
      energyAddedKwh: kwh,
      timeToFull: _timeToFull(soc, s.mode),
      status: soc >= 100 ? ChargingStatus.full : ChargingStatus.charging,
    );
    _store.notify();
  }

  ChargingSession? _get(String id) => _store.charging[id];

  @override
  Future<Result<ChargingSession>> setMode(String sessionId, ChargingMode mode) => _ctl.run('charging.mode', () {
    final s = _get(sessionId);
    if (s == null) return const Result.err(NotFoundFailure('This session has ended.'));
    final next = s.copyWith(mode: mode, timeToFull: _timeToFull(s.soc, mode));
    _store.charging[sessionId] = next;
    _store.notify();
    return Result.ok(next);
  });

  @override
  Future<Result<ChargingSession>> setNotifyAtFull(String sessionId, {required bool notify}) =>
      _ctl.run('charging.notify', () {
        final s = _get(sessionId);
        if (s == null) return const Result.err(NotFoundFailure('This session has ended.'));
        final next = s.copyWith(notifyAtFull: notify);
        _store.charging[sessionId] = next;
        _store.notify();
        return Result.ok(next);
      });

  @override
  Future<Result<ChargingSession>> stop(String sessionId) => _ctl.run('charging.stop', () {
    final s = _get(sessionId);
    if (s == null) return const Result.err(NotFoundFailure('This session has ended.'));
    final cost = (s.energyAddedKwh * _ratePerKwh).roundToDouble();
    final next = s.copyWith(status: ChargingStatus.stopped, costInr: cost);
    _store.charging.remove(sessionId);
    _store
      ..balanceInr -= cost
      ..addTransaction(
        WalletTxn(
          id: _store.nextId('txn'),
          kind: TxnKind.chargingSession,
          title: 'Charging session',
          place: s.stationName.split(' ').first,
          at: _store.now,
          amountInr: -cost,
        ),
      )
      ..notify();
    return Result.ok(next);
  });
}
