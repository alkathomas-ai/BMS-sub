import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../domain/station_health.dart';

class StationsState extends Equatable {
  const StationsState({
    this.status = ViewStatus.loading,
    this.stations = const [],
    this.alerts = const [],
    this.filter = StationFilter.all,
    this.query = '',
    this.error,
  });

  final ViewStatus status;
  final List<Station> stations;

  /// Open (unresolved) alerts.
  final List<Alert> alerts;

  /// Segmented filter on the Stations tab.
  final StationFilter filter;

  /// Search text (matches the station name or area, case-insensitive).
  final String query;
  final String? error;

  Map<String, String> get stationNames => {for (final s in stations) s.id: s.name};

  bool _matchesQuery(Station s) {
    final q = query.trim().toLowerCase();
    return q.isEmpty || s.name.toLowerCase().contains(q) || s.area.toLowerCase().contains(q);
  }

  /// Stations matching [filter] and [query].
  List<Station> get visible => [
    for (final s in stations)
      if (filter.matches(s) && _matchesQuery(s)) s,
  ];

  /// Stations per filter (for the segment counts), with the search applied.
  int countFor(StationFilter f) => stations.where((s) => f.matches(s) && _matchesQuery(s)).length;

  StationsState copyWith({
    ViewStatus? status,
    List<Station>? stations,
    List<Alert>? alerts,
    StationFilter? filter,
    String? query,
    String? error,
  }) => StationsState(
    status: status ?? this.status,
    stations: stations ?? this.stations,
    alerts: alerts ?? this.alerts,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    error: error,
  );

  @override
  List<Object?> get props => [status, stations, alerts, filter, query, error];
}

/// Stations tab: my stations (live), open alerts, filter and search.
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

  void setFilter(StationFilter f) => emit(state.copyWith(filter: f));
  void setQuery(String q) => emit(state.copyWith(query: q));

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
