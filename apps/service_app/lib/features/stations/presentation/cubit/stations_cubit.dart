import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

/// Station filter pills (SM 09).
enum StationFilter {
  attention('Needs attention'),
  all('All'),
  healthy('Healthy')
  ;

  const StationFilter(this.label);
  final String label;
}

/// Bay health per station: locked = locked out or faulted; empty = no pack.
extension StationHealth on Station {
  bool isLocked(Bay b) => b.lockedOut || b.state == BayState.faulted;
  int get lockedCount => bays.where(isLocked).length;
  int get emptyCount => bays.where((b) => !isLocked(b) && b.state == BayState.empty).length;
  int get liveCount => bays.length - lockedCount - emptyCount;
  bool get needsAttention => lockedCount > 0 || !isOnline;
}

class StationsState extends Equatable {
  const StationsState({
    this.status = LoadStatus.loading,
    this.stations = const [],
    this.filter = StationFilter.attention,
    this.query = '',
    this.error,
  });

  final LoadStatus status;
  final List<Station> stations;
  final StationFilter filter;
  final String query;
  final String? error;

  int count(StationFilter f) => switch (f) {
    StationFilter.all => stations.length,
    StationFilter.attention => stations.where((s) => s.needsAttention).length,
    StationFilter.healthy => stations.where((s) => !s.needsAttention).length,
  };

  /// Filtered (or searched) stations, worst first.
  List<Station> get visible {
    final q = query.trim().toLowerCase();
    final list = stations.where((s) {
      if (q.isNotEmpty) return s.name.toLowerCase().contains(q) || s.area.toLowerCase().contains(q);
      return switch (filter) {
        StationFilter.all => true,
        StationFilter.attention => s.needsAttention,
        StationFilter.healthy => !s.needsAttention,
      };
    }).toList()..sort((a, b) => b.lockedCount.compareTo(a.lockedCount));
    return list;
  }

  int get totalBays => stations.fold(0, (n, s) => n + s.bays.length);
  int get lockedBays => stations.fold(0, (n, s) => n + s.lockedCount);
  int get emptyBays => stations.fold(0, (n, s) => n + s.emptyCount);
  int get liveBays => totalBays - lockedBays - emptyBays;

  StationsState copyWith({
    LoadStatus? status,
    List<Station>? stations,
    StationFilter? filter,
    String? query,
    String? error,
  }) => StationsState(
    status: status ?? this.status,
    stations: stations ?? this.stations,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, stations, filter, query, error];
}

/// SM 09 Stations (also feeds the Created screen's cabinet graphic).
class StationsCubit extends Cubit<StationsState> with StreamSubscriptions {
  StationsCubit(this._repo) : super(const StationsState()) {
    _subscribe();
  }

  final StationRepository _repo;

  void _subscribe() {
    listenTo<List<Station>>(
      _repo.watchStations(),
      (list) => emit(state.copyWith(status: LoadStatus.ready, stations: list)),
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  void setFilter(StationFilter f) => emit(state.copyWith(filter: f));
  void search(String q) => emit(state.copyWith(query: q));
}
