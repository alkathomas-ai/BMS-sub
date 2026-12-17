import 'dart:async';

import 'package:bms_maps/bms_maps.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../account/domain/profile_models.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../../domain/assist_models.dart';

class AssistState extends Equatable {
  const AssistState({
    this.status = LoadStatus.loading,
    this.vehicle,
    this.pack,
    this.issue = AssistIssue.batteryOut,
    this.optionIndex = 0,
    this.shareLocation = true,
    this.note = '',
    this.location = assistHere,
    this.landmark = '',
    this.requestId,
    this.stage = AssistStage.received,
    this.minutesLeft = 0,
    this.error,
  });

  final LoadStatus status;
  final Vehicle? vehicle;
  final BatteryPack? pack;
  final AssistIssue issue;
  final int optionIndex;
  final bool shareLocation;
  final String note;

  /// Where help should come to (picked on the Google map).
  final LatLng location;

  /// What the rider calls the spot ("next to the petrol pump").
  final String landmark;

  /// The spot as shown to the rider.
  String get locationLabel => landmark.isNotEmpty
      ? landmark
      : location == assistHere
      ? assistHereLabel
      : 'Pinned on the map';

  /// Set once help has been requested.
  final String? requestId;
  final AssistStage stage;
  final int minutesLeft;
  final String? error;

  bool get requested => requestId != null;
  AssistOption get option => issue.options[optionIndex.clamp(0, issue.options.length - 1)];

  /// 0 (just requested) → 1 (engineer arrived), for the van on the map.
  double get progress => switch (stage) {
    AssistStage.received || AssistStage.assigned => 0,
    AssistStage.onTheWay => 1 - minutesLeft / option.etaMin,
    _ => 1,
  };

  LatLng get vanPosition {
    final from = assistVanStartFor(location);
    return LatLng(
      from.latitude + (location.latitude - from.latitude) * progress,
      from.longitude + (location.longitude - from.longitude) * progress,
    );
  }

  AssistState copyWith({
    LoadStatus? status,
    Vehicle? vehicle,
    BatteryPack? pack,
    AssistIssue? issue,
    int? optionIndex,
    bool? shareLocation,
    String? note,
    LatLng? location,
    String? landmark,
    String? requestId,
    bool clearRequest = false,
    AssistStage? stage,
    int? minutesLeft,
    String? error,
  }) => AssistState(
    status: status ?? this.status,
    vehicle: vehicle ?? this.vehicle,
    pack: pack ?? this.pack,
    issue: issue ?? this.issue,
    optionIndex: optionIndex ?? this.optionIndex,
    shareLocation: shareLocation ?? this.shareLocation,
    note: note ?? this.note,
    location: location ?? this.location,
    landmark: landmark ?? this.landmark,
    requestId: clearRequest ? null : (requestId ?? this.requestId),
    stage: stage ?? this.stage,
    minutesLeft: minutesLeft ?? this.minutesLeft,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    vehicle,
    pack,
    issue,
    optionIndex,
    shareLocation,
    note,
    location,
    landmark,
    requestId,
    stage,
    minutesLeft,
    error,
  ];
}

/// Road assistance: pick the problem, pick how help comes, track it. Mock
/// backend: the engineer is assigned straight away and drives in; [tick] is
/// the simulated time per step (a minute of ETA each).
class AssistCubit extends Cubit<AssistState> {
  AssistCubit(this._profile, {this.tick = const Duration(seconds: 6)}) : super(const AssistState());
  final RiderProfileRepository _profile;
  final Duration tick;
  Timer? _timer;
  var _no = 231;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _profile.profile();
    if (isClosed) return;
    final p = r.valueOrNull;
    if (p == null) {
      emit(
        state.copyWith(status: LoadStatus.failure, error: r.failureOrNull?.message ?? 'Couldn’t load your vehicle.'),
      );
      return;
    }
    emit(state.copyWith(status: LoadStatus.ready, vehicle: p.vehicle, pack: p.pack));
  }

  void pickIssue(AssistIssue i) => emit(state.copyWith(issue: i, optionIndex: 0));
  void pickOption(int i) => emit(state.copyWith(optionIndex: i));
  void setShare({required bool on}) => emit(state.copyWith(shareLocation: on));
  void setNote(String text) => emit(state.copyWith(note: text));

  /// Where help should come to, picked on the map.
  void setLocation(LatLng at, {String landmark = ''}) => emit(state.copyWith(location: at, landmark: landmark.trim()));

  /// Sends the request; the timeline then advances on its own.
  void request() {
    if (state.requested) return;
    _timer?.cancel();
    emit(
      state.copyWith(
        requestId: 'RA-0${_no++}',
        stage: AssistStage.assigned,
        minutesLeft: state.option.etaMin,
      ),
    );
    _timer = Timer.periodic(tick, (_) => _advance());
  }

  void _advance() {
    if (!state.requested) return;
    switch (state.stage) {
      case AssistStage.received || AssistStage.assigned:
        emit(state.copyWith(stage: AssistStage.onTheWay));
      case AssistStage.onTheWay:
        final left = state.minutesLeft - 2;
        if (left <= 0) {
          emit(state.copyWith(stage: AssistStage.fixed, minutesLeft: 0));
        } else {
          emit(state.copyWith(minutesLeft: left));
        }
      case AssistStage.fixed:
        emit(state.copyWith(stage: AssistStage.rolling));
        _timer?.cancel();
      case AssistStage.rolling:
        _timer?.cancel();
    }
  }

  /// Cancels the request (back to choosing how help comes).
  void cancel() {
    _timer?.cancel();
    emit(state.copyWith(clearRequest: true, stage: AssistStage.received, minutesLeft: 0));
  }

  /// Clears a finished request so the next one starts fresh.
  void reset() {
    _timer?.cancel();
    emit(
      state.copyWith(
        clearRequest: true,
        stage: AssistStage.received,
        minutesLeft: 0,
        issue: AssistIssue.batteryOut,
        optionIndex: 0,
        note: '',
        landmark: '',
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
