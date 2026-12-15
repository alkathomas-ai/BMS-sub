import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../domain/swap_summary.dart';

class SwapsState extends Equatable {
  const SwapsState({this.status = ViewStatus.loading, this.station, this.records = const [], this.filter, this.error});

  final ViewStatus status;
  final Station? station;
  final List<SwapRecord> records;

  /// null = All.
  final SwapStatus? filter;
  final String? error;

  SwapSummary get summary => SwapSummary.of(records, swapsToday: station?.swapsToday ?? 0);

  int countOf(SwapStatus s) => records.where((r) => r.status == s).length;

  List<SwapRecord> get visible => [
    for (final r in records)
      if (filter == null || r.status == filter) r,
  ];

  SwapsState copyWith({
    ViewStatus? status,
    Station? station,
    List<SwapRecord>? records,
    SwapStatus? Function()? filter,
    String? error,
  }) => SwapsState(
    status: status ?? this.status,
    station: station ?? this.station,
    records: records ?? this.records,
    filter: filter == null ? this.filter : filter(),
    error: error,
  );

  @override
  List<Object?> get props => [status, station, records, filter, error];
}

/// Today's swap log for one station.
class SwapsCubit extends Cubit<SwapsState> {
  SwapsCubit({required this.stationId, required StationRepository stations})
    : _stations = stations,
      super(const SwapsState()) {
    _subscribe();
  }

  final String stationId;
  final StationRepository _stations;
  final _subs = <StreamSubscription<Object?>>[];

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    void fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load today’s swaps.'));
    _subs
      ..clear()
      ..add(
        _stations.watchStations().listen(
          (l) => emit(state.copyWith(station: l.where((s) => s.id == stationId).firstOrNull)),
          onError: fail,
        ),
      )
      ..add(
        _stations.watchSwapsToday(stationId: stationId).listen((l) {
          final sorted = [...l]..sort((a, b) => b.at.compareTo(a.at));
          emit(state.copyWith(status: ViewStatus.ready, records: sorted));
        }, onError: fail),
      );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  void setFilter(SwapStatus? s) => emit(state.copyWith(filter: () => s));

  @override
  Future<void> close() async {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    return super.close();
  }
}
