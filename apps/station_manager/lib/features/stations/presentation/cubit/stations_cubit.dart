import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';

class StationsState extends Equatable {
  const StationsState({
    this.status = ViewStatus.loading,
    this.stations = const [],
    this.alerts = const [],
    this.error,
  });

  final ViewStatus status;
  final List<Station> stations;

  /// Open (unresolved) alerts.
  final List<Alert> alerts;
  final String? error;

  Map<String, String> get stationNames => {for (final s in stations) s.id: s.name};

  StationsState copyWith({ViewStatus? status, List<Station>? stations, List<Alert>? alerts, String? error}) =>
      StationsState(
        status: status ?? this.status,
        stations: stations ?? this.stations,
        alerts: alerts ?? this.alerts,
        error: error,
      );

  @override
  List<Object?> get props => [status, stations, alerts, error];
}

/// Home dashboard: my stations (live) + open alerts.
class StationsCubit extends Cubit<StationsState> {
  StationsCubit(this._stations, this._alerts) : super(const StationsState()) {
    _subscribe();
  }

  final StationRepository _stations;
  final AlertRepository _alerts;
  final _subs = <StreamSubscription<Object?>>[];

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs
      ..clear()
      ..add(
        _stations.watchStations().listen(
          (list) => emit(state.copyWith(status: ViewStatus.ready, stations: list)),
          onError: (Object e) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load your stations.')),
        ),
      )
      ..add(
        _alerts.watchAlerts().listen(
          (list) => emit(
            state.copyWith(
              alerts: [
                for (final a in list)
                  if (!a.resolved) a,
              ],
            ),
          ),
          onError: (Object _) {},
        ),
      );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    return super.close();
  }
}
