import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../../bay_control/data/command_log.dart';
import '../../../bay_control/domain/bay_command.dart';
import '../../domain/station_activity.dart';

enum StationView { bays, chargers, bookings, activity }

class StationDetailState extends Equatable {
  const StationDetailState({
    this.status = ViewStatus.loading,
    this.station,
    this.swaps = const [],
    this.alerts = const [],
    this.commands = const [],
    this.view = StationView.bays,
    this.cabinetId,
    this.activityFilter,
    this.error,
  });

  final ViewStatus status;
  final Station? station;
  final List<SwapRecord> swaps;
  final List<Alert> alerts;
  final List<DeviceCommand> commands;
  final StationView view;

  /// Selected cabinet (defaults to the first).
  final String? cabinetId;

  /// Activity filter; null = All.
  final ActivityKind? activityFilter;
  final String? error;

  Cabinet? get cabinet {
    final cabs = station?.cabinets ?? const <Cabinet>[];
    return cabs.where((c) => c.id == cabinetId).firstOrNull ?? cabs.firstOrNull;
  }

  /// Bays currently held for a rider.
  List<Bay> get bookings => [
    for (final b in station?.bays ?? const <Bay>[])
      if (b.state == BayState.reserved || b.holdUntil != null) b,
  ];

  List<ActivityItem> get activity => [
    for (final a in stationActivity(swaps: swaps, alerts: alerts, commands: commands))
      if (activityFilter == null || a.kind == activityFilter) a,
  ];

  StationDetailState copyWith({
    ViewStatus? status,
    Station? station,
    List<SwapRecord>? swaps,
    List<Alert>? alerts,
    List<DeviceCommand>? commands,
    StationView? view,
    String? cabinetId,
    ActivityKind? Function()? activityFilter,
    String? error,
  }) => StationDetailState(
    status: status ?? this.status,
    station: station ?? this.station,
    swaps: swaps ?? this.swaps,
    alerts: alerts ?? this.alerts,
    commands: commands ?? this.commands,
    view: view ?? this.view,
    cabinetId: cabinetId ?? this.cabinetId,
    activityFilter: activityFilter == null ? this.activityFilter : activityFilter(),
    error: error,
  );

  @override
  List<Object?> get props => [status, station, swaps, alerts, commands, view, cabinetId, activityFilter, error];
}

/// One station: KPIs, bays by cabinet, chargers, bookings, activity, station commands.
class StationDetailCubit extends Cubit<StationDetailState> {
  StationDetailCubit({
    required this.stationId,
    required StationRepository stations,
    required AlertRepository alerts,
    required CommandLog log,
  }) : _stations = stations,
       _alerts = alerts,
       _log = log,
       super(const StationDetailState()) {
    _subscribe();
  }

  final String stationId;
  final StationRepository _stations;
  final AlertRepository _alerts;
  final CommandLog _log;
  final _subs = <StreamSubscription<Object?>>[];

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    void fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load this station.'));
    _subs
      ..clear()
      ..add(
        _stations.watchStations().listen((list) {
          final s = list.where((x) => x.id == stationId).firstOrNull;
          emit(
            s == null
                ? state.copyWith(status: ViewStatus.error, error: 'This station isn’t one of yours.')
                : state.copyWith(status: ViewStatus.ready, station: s),
          );
        }, onError: fail),
      )
      ..add(
        _stations.watchSwapsToday(stationId: stationId).listen((l) => emit(state.copyWith(swaps: l)), onError: fail),
      )
      ..add(
        _alerts.watchAlerts().listen(
          (l) => emit(
            state.copyWith(
              alerts: [
                for (final a in l)
                  if (a.stationId == stationId) a,
              ],
            ),
          ),
          onError: fail,
        ),
      )
      ..add(
        _log.watch().listen(
          (l) => emit(
            state.copyWith(
              commands: [
                for (final c in l)
                  if (c.stationId == stationId) c,
              ],
            ),
          ),
        ),
      );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  void setView(StationView v) => emit(state.copyWith(view: v));
  void setCabinet(String id) => emit(state.copyWith(cabinetId: id));
  void setActivityFilter(ActivityKind? k) => emit(state.copyWith(activityFilter: () => k));

  Future<Result<Object?>> runStationCommand(StationCommand c) => _send(c.type);

  /// Releases an expired hold on [bay].
  Future<Result<Object?>> releaseHold(Bay bay) =>
      _send(CommandType.releaseHold, cabinetId: bay.cabinetId, bayNumber: bay.number);

  Future<Result<Object?>> _send(CommandType type, {String? cabinetId, int? bayNumber}) async {
    final r = await _stations.sendCommand(type: type, stationId: stationId, cabinetId: cabinetId, bayNumber: bayNumber);
    if (r case Ok(:final value)) _log.add(value);
    return r;
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    return super.close();
  }
}
