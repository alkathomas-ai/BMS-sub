import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../stations/domain/rider_station_repository.dart';
import '../../../stations/domain/station_models.dart';

enum HoldPhase { loading, active, expired, cancelled, failure }

class ReservationState extends Equatable {
  const ReservationState({
    this.phase = HoldPhase.loading,
    this.reservation,
    this.remaining = Duration.zero,
    this.cancelling = false,
    this.error,
    this.message,
  });

  final HoldPhase phase;
  final Reservation? reservation;
  final Duration remaining;
  final bool cancelling;
  final String? error;
  final UiMessage? message;

  /// Ring progress: the share of the hold still left.
  double get fraction {
    final total = reservation?.length.inSeconds ?? 900;
    return total == 0 ? 0 : (remaining.inSeconds / total).clamp(0, 1);
  }

  ReservationState copyWith({
    HoldPhase? phase,
    Reservation? reservation,
    Duration? remaining,
    bool? cancelling,
    String? error,
    UiMessage? message,
  }) => ReservationState(
    phase: phase ?? this.phase,
    reservation: reservation ?? this.reservation,
    remaining: remaining ?? this.remaining,
    cancelling: cancelling ?? this.cancelling,
    error: error ?? this.error,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [phase, reservation, remaining, cancelling, error, message];
}

/// Pack hold with a 1 s countdown. On expiry the hold is released and the
/// booking is a no-show.
class ReservationCubit extends Cubit<ReservationState> {
  ReservationCubit(this._repo, {required this.stationId, Clock clock = const SystemClock()})
    : _clock = clock,
      super(const ReservationState());

  final RiderStationRepository _repo;
  final String stationId;
  final Clock _clock;
  Timer? _timer;

  /// Shows the active hold, or places one at [stationId].
  Future<void> load() async {
    emit(const ReservationState());
    final active = await _repo.activeReservation();
    if (isClosed) return;
    final current = active.valueOrNull;
    final r = current != null ? Result.ok(current) : await _repo.reserve(stationId);
    if (isClosed) return;
    r.fold((f) => emit(ReservationState(phase: HoldPhase.failure, error: f.message)), (rsv) {
      emit(ReservationState(phase: HoldPhase.active, reservation: rsv, remaining: rsv.remaining(_clock.now())));
      _startTimer();
    });
  }

  /// The held station (for directions); null when it can't be loaded.
  Future<RiderStation?> station() async => (await _repo.station(stationId)).valueOrNull;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// Advances the countdown (called every second; public for tests).
  void tick() {
    final rsv = state.reservation;
    if (rsv == null || state.phase != HoldPhase.active) return;
    final left = rsv.remaining(_clock.now());
    if (left == Duration.zero) {
      _timer?.cancel();
      emit(
        state.copyWith(
          phase: HoldPhase.expired,
          remaining: Duration.zero,
          reservation: rsv.copyWith(status: ReservationStatus.noShow),
          message: uiMessage('Hold expired · pack released', error: true),
        ),
      );
      return;
    }
    emit(state.copyWith(remaining: left));
  }

  Future<bool> cancel() async {
    final rsv = state.reservation;
    if (rsv == null) return false;
    emit(state.copyWith(cancelling: true));
    final r = await _repo.cancelReservation(rsv.id);
    if (isClosed) return false;
    return r.fold(
      (f) {
        emit(state.copyWith(cancelling: false, message: uiMessage(f.message, error: true)));
        return false;
      },
      (_) {
        _timer?.cancel();
        emit(
          state.copyWith(
            cancelling: false,
            phase: HoldPhase.cancelled,
            reservation: rsv.copyWith(status: ReservationStatus.cancelled),
            message: uiMessage('Hold cancelled · pack released'),
          ),
        );
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
