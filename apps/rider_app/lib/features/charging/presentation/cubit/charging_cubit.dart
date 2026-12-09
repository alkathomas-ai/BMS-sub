import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../domain/charging_models.dart';
import '../../domain/charging_repository.dart';

class ChargingState extends Equatable {
  const ChargingState({
    this.status = LoadStatus.loading,
    this.session,
    this.stopping = false,
    this.error,
    this.message,
  });

  final LoadStatus status;
  final ChargingSession? session;
  final bool stopping;
  final String? error;
  final UiMessage? message;

  ChargingState copyWith({
    LoadStatus? status,
    ChargingSession? session,
    bool? stopping,
    String? error,
    UiMessage? message,
  }) => ChargingState(
    status: status ?? this.status,
    session: session ?? this.session,
    stopping: stopping ?? this.stopping,
    error: error ?? this.error,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [status, session, stopping, error, message];
}

class ChargingCubit extends Cubit<ChargingState> {
  ChargingCubit(this._repo, {required this.stationId}) : super(const ChargingState());
  final ChargingRepository _repo;
  final String stationId;
  StreamSubscription<ChargingSession>? _sub;

  Future<void> start() async {
    emit(const ChargingState());
    final r = await _repo.start(stationId);
    if (isClosed) return;
    r.fold((f) => emit(ChargingState(status: LoadStatus.failure, error: f.message)), (s) {
      emit(ChargingState(status: LoadStatus.ready, session: s));
      unawaited(_sub?.cancel());
      _sub = _repo.watch(s.id).listen((live) {
        if (!isClosed && live.status != ChargingStatus.stopped) emit(state.copyWith(session: live));
      });
    });
  }

  Future<void> setMode(ChargingMode mode) async {
    final s = state.session;
    if (s == null || s.mode == mode) return;
    emit(state.copyWith(session: s.copyWith(mode: mode)));
    final r = await _repo.setMode(s.id, mode);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(session: s, message: uiMessage(f.message, error: true))),
      (next) => emit(state.copyWith(session: next, message: uiMessage('Switched to ${mode.title.toLowerCase()}'))),
    );
  }

  Future<void> setNotify({required bool notify}) async {
    final s = state.session;
    if (s == null) return;
    emit(state.copyWith(session: s.copyWith(notifyAtFull: notify)));
    final r = await _repo.setNotifyAtFull(s.id, notify: notify);
    if (isClosed) return;
    r.fold((f) => emit(state.copyWith(session: s, message: uiMessage(f.message, error: true))), (_) {});
  }

  /// Returns the stopped session (with cost) on success.
  Future<ChargingSession?> stop() async {
    final s = state.session;
    if (s == null) return null;
    emit(state.copyWith(stopping: true));
    final r = await _repo.stop(s.id);
    if (isClosed) return null;
    return r.fold(
      (f) {
        emit(state.copyWith(stopping: false, message: uiMessage(f.message, error: true)));
        return null;
      },
      (stopped) {
        unawaited(_sub?.cancel());
        emit(state.copyWith(stopping: false, session: stopped));
        return stopped;
      },
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
