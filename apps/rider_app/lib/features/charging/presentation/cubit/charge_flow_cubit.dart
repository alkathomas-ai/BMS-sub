import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../../../stations/domain/rider_station_repository.dart';
import '../../../stations/domain/station_models.dart';
import '../../../wallet/domain/wallet_repository.dart';
import '../../domain/charge_spots.dart';
import '../../domain/charging_models.dart';
import '../../domain/charging_repository.dart';

class ChargeFlowState extends Equatable {
  const ChargeFlowState({
    this.status = LoadStatus.loading,
    this.error,
    this.stations = const [],
    this.kind = ChargerKind.all,
    this.spotKey,
    this.stationId,
    this.chargerId,
    this.batteryPct = 0,
    this.balanceInr = 0,
    this.duesInr = 0,
    this.duesBlocked = false,
    this.session,
    this.payMethod = ChargePayMethod.wallet,
    this.busy = false,
    this.message,
  });

  final LoadStatus status;
  final String? error;
  final List<RiderStation> stations;

  /// 13a charger-type tab.
  final ChargerKind kind;

  /// 13a selected row (see [ChargeSpot.key]).
  final String? spotKey;

  /// The station the rider is charging at (13a2 onwards).
  final String? stationId;

  /// The charger picked on 13a2 / unlocked on 13d.
  final String? chargerId;
  final int batteryPct;
  final double balanceInr;

  /// Unpaid dues: a charger won't unlock until they're cleared.
  final double duesInr;

  /// A scan was refused for [duesInr]: 13d shows the dues card until paid.
  final bool duesBlocked;
  final ChargingSession? session;
  final ChargePayMethod payMethod;

  /// A charger command is in flight (buttons show a spinner).
  final bool busy;
  final UiMessage? message;

  List<ChargeSpot> get spots => ChargeSpot.near(stations, kind);
  ChargeSpot? get spot => spots.where((s) => s.key == spotKey).firstOrNull ?? spots.firstOrNull;

  RiderStation? get station =>
      stations.where((s) => s.id == (session?.stationId ?? stationId ?? spot?.station.id)).firstOrNull;

  /// Chargers at [station]: free ones first, then by name.
  List<Charger> get chargers {
    final list = [...?station?.chargers]
      ..sort((a, b) => a.isFree == b.isFree ? a.name.compareTo(b.name) : (a.isFree ? -1 : 1));
    return list;
  }

  Charger? get charger {
    final id = session?.chargerId ?? chargerId;
    return station?.chargers.where((c) => c.id == id).firstOrNull ??
        (spot?.station.id == station?.id ? spot?.best : null) ??
        chargers.where((c) => c.isFree).firstOrNull;
  }

  ChargeFlowState copyWith({
    LoadStatus? status,
    String? error,
    List<RiderStation>? stations,
    ChargerKind? kind,
    String? spotKey,
    String? stationId,
    String? chargerId,
    int? batteryPct,
    double? balanceInr,
    double? duesInr,
    bool? duesBlocked,
    ChargingSession? session,
    bool clearSession = false,
    ChargePayMethod? payMethod,
    bool? busy,
    UiMessage? message,
  }) => ChargeFlowState(
    status: status ?? this.status,
    error: error ?? this.error,
    stations: stations ?? this.stations,
    kind: kind ?? this.kind,
    spotKey: spotKey ?? this.spotKey,
    stationId: stationId ?? this.stationId,
    chargerId: chargerId ?? this.chargerId,
    batteryPct: batteryPct ?? this.batteryPct,
    balanceInr: balanceInr ?? this.balanceInr,
    duesInr: duesInr ?? this.duesInr,
    duesBlocked: duesBlocked ?? this.duesBlocked,
    session: clearSession ? null : session ?? this.session,
    payMethod: payMethod ?? this.payMethod,
    busy: busy ?? this.busy,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [
    status,
    error,
    stations,
    kind,
    spotKey,
    stationId,
    chargerId,
    batteryPct,
    balanceInr,
    duesInr,
    duesBlocked,
    session,
    payMethod,
    busy,
    message,
  ];
}

/// Drives the charge flow 13a → 13i: finding a charger, unlocking it,
/// the live session and paying for it.
class ChargeFlowCubit extends Cubit<ChargeFlowState> {
  ChargeFlowCubit({
    required ChargingRepository charging,
    required RiderStationRepository stations,
    required WalletRepository wallet,
    required RiderProfileRepository profile,
    Clock clock = const SystemClock(),
    String? stationId,
  }) : _charging = charging,
       _clock = clock,
       _stations = stations,
       _wallet = wallet,
       _profile = profile,
       super(ChargeFlowState(stationId: stationId));

  final ChargingRepository _charging;
  final RiderStationRepository _stations;
  final WalletRepository _wallet;
  final RiderProfileRepository _profile;
  final Clock _clock;
  StreamSubscription<ChargingSession>? _live;

  DateTime get now => _clock.now();

  Future<void> start() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (stations, active, wallet, profile) = await (
      _stations.nearbyStations(),
      _charging.active(),
      _wallet.wallet(),
      _profile.profile(),
    ).wait;
    if (isClosed) return;
    final failure = stations.failureOrNull ?? active.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, error: failure.message));
      return;
    }
    final session = active.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.ready,
        stations: stations.valueOrNull,
        balanceInr: wallet.valueOrNull?.balanceInr,
        duesInr: wallet.valueOrNull?.duesInr,
        batteryPct: profile.valueOrNull?.pack.soc,
        session: session,
        stationId: session?.stationId,
        chargerId: session?.chargerId,
      ),
    );
    if (session != null) _watch(session.id);
  }

  void _watch(String id) {
    unawaited(_live?.cancel());
    _live = _charging.watch(id).listen((s) {
      if (!isClosed) emit(state.copyWith(session: s));
    });
  }

  void _fail(Failure f) => emit(state.copyWith(busy: false, message: uiMessage(f.message, error: true)));

  // 13a ----------------------------------------------------------------------

  void setKind(ChargerKind kind) {
    final spots = ChargeSpot.near(state.stations, kind);
    final keep = spots.any((s) => s.key == state.spotKey);
    emit(state.copyWith(kind: kind, spotKey: keep ? state.spotKey : spots.firstOrNull?.key));
  }

  void selectSpot(String key) => emit(state.copyWith(spotKey: key));

  /// 13a → 13b: heading to the selected spot's best charger.
  void headTo(ChargeSpot spot) =>
      emit(state.copyWith(spotKey: spot.key, stationId: spot.station.id, chargerId: spot.best.id));

  // 13a2 ---------------------------------------------------------------------

  /// The rider is at [stationId]: preselect its first free charger.
  void arriveAt(String stationId) {
    final station = state.stations.where((s) => s.id == stationId).firstOrNull;
    final free = station?.chargers.where((c) => c.isFree).toList() ?? const <Charger>[];
    final keep = free.any((c) => c.id == state.chargerId) ? state.chargerId : free.firstOrNull?.id;
    emit(state.copyWith(stationId: stationId, chargerId: keep));
  }

  void pickCharger(Charger c) {
    if (c.isFree) emit(state.copyWith(chargerId: c.id));
  }

  // 13d ----------------------------------------------------------------------

  /// Unlocks the picked charger, or the one a scanned QR points at. Returns
  /// true when the charger is unlocked.
  Future<bool> unlock({ChargerQr? qr, String? code}) async {
    final stationId = qr?.stationId ?? state.station?.id;
    final chargerId = qr?.chargerId ?? state.charger?.id;
    if (stationId == null || chargerId == null) return false;
    if (state.station != null && stationId != state.station!.id) {
      final here = state.station!.name;
      emit(
        state.copyWith(message: uiMessage('That charger isn’t at $here. Scan the one in front of you.', error: true)),
      );
      return false;
    }
    emit(state.copyWith(busy: true));
    final r = await _charging.unlock(stationId, chargerId, code: code);
    if (isClosed) return false;
    final f = r.failureOrNull;
    if (f != null) {
      // Refused for unpaid dues: show the dues card (no toast, the card says
      // it). Anything else is a toast.
      await refreshWallet();
      if (isClosed) return false;
      if (f is ConflictFailure && state.duesInr > 0) {
        emit(state.copyWith(busy: false, duesBlocked: true));
      } else {
        _fail(f);
      }
      return false;
    }
    return r.fold(
      (_) => false,
      (s) {
        emit(state.copyWith(busy: false, session: s, stationId: s.stationId, chargerId: s.chargerId));
        _watch(s.id);
        return true;
      },
    );
  }

  // 13e ----------------------------------------------------------------------

  Future<void> plugIn() => _command(_charging.plugIn);

  Future<bool> startCharging() => _command(_charging.startCharging);

  /// Gives an unlocked charger back (leaving 13e).
  Future<void> release() async {
    final s = state.session;
    if (s == null) return;
    await _charging.release(s.id);
    await _live?.cancel();
    if (!isClosed) emit(state.copyWith(clearSession: true));
  }

  // 13f ----------------------------------------------------------------------

  Future<void> setNotify({required bool notify}) async {
    final s = state.session;
    if (s == null) return;
    emit(state.copyWith(session: s.copyWith(notifyAtFull: notify)));
    final r = await _charging.setNotifyAtFull(s.id, notify: notify);
    if (!isClosed) r.fold((f) => emit(state.copyWith(session: s, message: uiMessage(f.message, error: true))), (_) {});
  }

  Future<bool> stop() => _command(_charging.stop);

  // 13h ----------------------------------------------------------------------

  void setPayMethod(ChargePayMethod m) => emit(state.copyWith(payMethod: m));

  Future<bool> pay() async {
    final ok = await _command((id) => _charging.pay(id, state.payMethod));
    if (ok && !isClosed) {
      // Don't hold up the receipt for these.
      unawaited(_live?.cancel());
      unawaited(refreshWallet());
    }
    return ok;
  }

  // Wallet & dues -------------------------------------------------------------

  /// Re-reads the balance and dues (after a top-up, a refusal, a payment).
  Future<void> refreshWallet() async {
    final w = (await _wallet.wallet()).valueOrNull;
    if (w != null && !isClosed) emit(state.copyWith(balanceInr: w.balanceInr, duesInr: w.duesInr));
  }

  /// Clears the dues from the wallet balance so a charger can be unlocked.
  Future<bool> payDues() async {
    if (state.busy || state.duesInr <= 0) return false;
    emit(state.copyWith(busy: true));
    final r = await _wallet.payDues();
    if (isClosed) return false;
    return r.fold(
      (f) {
        _fail(f);
        return false;
      },
      (w) {
        // No toast: it would sit over the Scan button the rider taps next,
        // and the dues banner going away already says it worked.
        emit(state.copyWith(busy: false, balanceInr: w.balanceInr, duesInr: w.duesInr, duesBlocked: false));
        return true;
      },
    );
  }

  Future<bool> _command(Future<Result<ChargingSession>> Function(String id) call) async {
    final s = state.session;
    if (s == null || state.busy) return false;
    emit(state.copyWith(busy: true));
    final r = await call(s.id);
    if (isClosed) return false;
    return r.fold(
      (f) {
        _fail(f);
        return false;
      },
      (next) {
        emit(state.copyWith(busy: false, session: next));
        return true;
      },
    );
  }

  @override
  Future<void> close() async {
    await _live?.cancel();
    return super.close();
  }
}
