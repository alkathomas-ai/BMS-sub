import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../account/domain/profile_models.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../../domain/trip_models.dart';

class TripState extends Equatable {
  const TripState({
    this.status = LoadStatus.loading,
    this.pack,
    this.destinationIndex = 0,
    this.modeIndex = 1,
    this.stopIndex = 0,
    this.held = false,
    this.remindBeforeSwap = true,
    this.replanOffline = true,
    this.shareLive = false,
    this.error,
  });

  final LoadStatus status;
  final BatteryPack? pack;
  final int destinationIndex;
  final int modeIndex;
  final int stopIndex;

  /// A pack is held at the chosen stop.
  final bool held;
  final bool remindBeforeSwap;
  final bool replanOffline;
  final bool shareLive;
  final String? error;

  TripDestination get destination => tripDestinations[destinationIndex];
  RideMode get mode => RideMode.values[modeIndex];

  TripPlan? get plan => pack == null ? null : TripPlan(destination: destination, mode: mode, soc: pack!.soc);

  /// The stop chosen on the route screen (null when the trip needs no swap).
  TripStopPlan? get stop {
    final p = plan;
    if (p == null || p.stops.isEmpty || p.covered) return null;
    return p.stops[stopIndex.clamp(0, p.stops.length - 1)];
  }

  TripState copyWith({
    LoadStatus? status,
    BatteryPack? pack,
    int? destinationIndex,
    int? modeIndex,
    int? stopIndex,
    bool? held,
    bool? remindBeforeSwap,
    bool? replanOffline,
    bool? shareLive,
    String? error,
  }) => TripState(
    status: status ?? this.status,
    pack: pack ?? this.pack,
    destinationIndex: destinationIndex ?? this.destinationIndex,
    modeIndex: modeIndex ?? this.modeIndex,
    stopIndex: stopIndex ?? this.stopIndex,
    held: held ?? this.held,
    remindBeforeSwap: remindBeforeSwap ?? this.remindBeforeSwap,
    replanOffline: replanOffline ?? this.replanOffline,
    shareLive: shareLive ?? this.shareLive,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    pack,
    destinationIndex,
    modeIndex,
    stopIndex,
    held,
    remindBeforeSwap,
    replanOffline,
    shareLive,
    error,
  ];
}

/// Plan a trip: pick where to, the riding mode, and the swap stop on the way.
class TripCubit extends Cubit<TripState> {
  TripCubit(this._profile) : super(const TripState());
  final RiderProfileRepository _profile;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _profile.profile();
    if (isClosed) return;
    final p = r.valueOrNull;
    if (p == null) {
      emit(
        state.copyWith(status: LoadStatus.failure, error: r.failureOrNull?.message ?? 'Couldn’t load your battery.'),
      );
      return;
    }
    emit(state.copyWith(status: LoadStatus.ready, pack: p.pack));
    _preselect();
  }

  void pickDestination(int i) {
    emit(state.copyWith(destinationIndex: i, held: false));
    _preselect();
  }

  void pickMode(int i) {
    emit(state.copyWith(modeIndex: i, held: false));
    _preselect();
  }

  void pickStop(int i) => emit(state.copyWith(stopIndex: i, held: false));

  /// Holds a pack at the chosen stop.
  void hold() => emit(state.copyWith(held: true));

  void toggle(TripToggle t) => emit(switch (t) {
    TripToggle.remind => state.copyWith(remindBeforeSwap: !state.remindBeforeSwap),
    TripToggle.replan => state.copyWith(replanOffline: !state.replanOffline),
    TripToggle.share => state.copyWith(shareLive: !state.shareLive),
  });

  /// The best stop is the farthest one that still leaves a reserve.
  void _preselect() {
    final p = state.plan;
    if (p != null) emit(state.copyWith(stopIndex: p.bestStopIndex));
  }
}

enum TripToggle { remind, replan, share }
