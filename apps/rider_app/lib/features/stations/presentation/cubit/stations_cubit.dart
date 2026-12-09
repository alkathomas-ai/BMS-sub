import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../domain/rider_station_repository.dart';
import '../../domain/station_models.dart';

class StationsState extends Equatable {
  const StationsState({
    this.status = LoadStatus.loading,
    this.stations = const [],
    this.filter = StationFilter.all,
    this.query = '',
    this.selectedId,
    this.error,
  });

  final LoadStatus status;
  final List<RiderStation> stations;
  final StationFilter filter;
  final String query;

  /// Station highlighted on the map (card / tooltip).
  final String? selectedId;
  final String? error;

  List<RiderStation> get visible {
    final q = query.trim().toLowerCase();
    return stations
        .where(filter.matches)
        .where((s) => q.isEmpty || s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q))
        .toList();
  }

  RiderStation? get selected =>
      stations.where((s) => s.id == selectedId).firstOrNull ??
      stations.where((s) => s.isBest).firstOrNull ??
      stations.firstOrNull;

  StationsState copyWith({
    LoadStatus? status,
    List<RiderStation>? stations,
    StationFilter? filter,
    String? query,
    String? selectedId,
    String? error,
  }) => StationsState(
    status: status ?? this.status,
    stations: stations ?? this.stations,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    selectedId: selectedId ?? this.selectedId,
    error: error,
  );

  @override
  List<Object?> get props => [status, stations, filter, query, selectedId, error];
}

class StationsCubit extends Cubit<StationsState> {
  StationsCubit(this._repo) : super(const StationsState());
  final RiderStationRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _repo.nearbyStations();
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (list) => emit(state.copyWith(status: LoadStatus.ready, stations: list)),
    );
  }

  void setFilter(StationFilter f) => emit(state.copyWith(filter: f));
  void search(String q) => emit(state.copyWith(query: q));
  void select(String id) => emit(state.copyWith(selectedId: id));
}
