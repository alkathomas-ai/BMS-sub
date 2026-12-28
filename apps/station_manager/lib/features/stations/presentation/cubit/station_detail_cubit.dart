import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/view_status.dart';
import '../../../bay_control/data/command_log.dart';
import '../../../bay_control/domain/bay_command.dart';
import '../../domain/station_activity.dart';

/// The four views of the station detail screen.
enum StationView { bays, chargers, bookings, activity }

/// Bays hotter than this are flagged on the bay cards (°C).
const kBayHotC = 45.0;

class StationDetailState extends Equatable {
  const StationDetailState({
    this.status = ViewStatus.loading,
    this.station,
    this.alerts = const [],
    this.workOrders = const [],
    this.cabinetId,
    this.view = StationView.bays,
    this.activityFilter = ActivityFilter.all,
    this.swaps = const [],
    this.commands = const [],
    this.error,
  });

  final ViewStatus status;
  final Station? station;

  /// Alerts raised at this station.
  final List<Alert> alerts;

  /// Open work orders at this station, newest first.
  final List<WorkOrder> workOrders;

  /// Selected cabinet (defaults to the first).
  final String? cabinetId;
  final StationView view;
  final ActivityFilter activityFilter;

  /// Today's swaps here (newest first) and commands this device sent here.
  final List<SwapRecord> swaps;
  final List<DeviceCommand> commands;
  final String? error;

  /// Bays holding a reservation (the Bookings view).
  List<Bay> get reservedBays => [
    for (final b in station?.bays ?? const <Bay>[])
      if (b.state == BayState.reserved) b,
  ];

  List<ActivityEvent> get activity => ActivityEvent.build(
    swaps: swaps,
    alerts: alerts,
    commands: commands,
    filter: activityFilter,
  );

  Cabinet? get cabinet {
    final cabs = station?.cabinets ?? const <Cabinet>[];
    return cabs.where((c) => c.id == cabinetId).firstOrNull ?? cabs.firstOrNull;
  }

  /// Bays that need attention: faulted, or holding a pack over [kBayHotC].
  int get needAttention => [
    for (final b in station?.bays ?? const <Bay>[])
      if (b.state == BayState.faulted || (b.pack?.tempC ?? 0) > kBayHotC) b,
  ].length;

  StationDetailState copyWith({
    ViewStatus? status,
    Station? station,
    List<Alert>? alerts,
    List<WorkOrder>? workOrders,
    String? cabinetId,
    StationView? view,
    ActivityFilter? activityFilter,
    List<SwapRecord>? swaps,
    List<DeviceCommand>? commands,
    String? error,
  }) => StationDetailState(
    status: status ?? this.status,
    station: station ?? this.station,
    alerts: alerts ?? this.alerts,
    workOrders: workOrders ?? this.workOrders,
    cabinetId: cabinetId ?? this.cabinetId,
    view: view ?? this.view,
    activityFilter: activityFilter ?? this.activityFilter,
    swaps: swaps ?? this.swaps,
    commands: commands ?? this.commands,
    error: error,
  );

  @override
  List<Object?> get props => [
    status,
    station,
    alerts,
    workOrders,
    cabinetId,
    view,
    activityFilter,
    swaps,
    commands,
    error,
  ];
}

/// One station: bays by cabinet, packs, open jobs, chargers, station commands.
class StationDetailCubit extends Cubit<StationDetailState> {
  /// [workOrders] falls back to the registered [WorkOrderRepository] until
  /// `di.dart` passes it explicitly.
  StationDetailCubit({
    required this.stationId,
    required StationRepository stations,
    required AlertRepository alerts,
    required CommandLog log,
    WorkOrderRepository? workOrders,
  }) : _stations = stations,
       _alerts = alerts,
       _log = log,
       _workOrders =
           workOrders ?? (GetIt.I.isRegistered<WorkOrderRepository>() ? GetIt.I<WorkOrderRepository>() : null),
       super(const StationDetailState()) {
    _subscribe();
  }

  final String stationId;
  final StationRepository _stations;
  final AlertRepository _alerts;
  final CommandLog _log;
  final WorkOrderRepository? _workOrders;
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
      );
    // Activity feeds are secondary: keep the station visible if they fail.
    _subs
      ..add(
        _stations
            .watchSwapsToday(stationId: stationId)
            .listen(
              (l) => emit(state.copyWith(swaps: [...l]..sort((a, b) => b.at.compareTo(a.at)))),
              onError: (Object _) {},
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
          onError: (Object _) {},
        ),
      );
    final wo = _workOrders;
    if (wo != null) {
      _subs.add(
        wo.watchWorkOrders().listen(
          (l) => emit(
            state.copyWith(
              workOrders: [
                for (final w in l)
                  if (w.asset.stationId == stationId && w.status.isOpen) w,
              ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
            ),
          ),
          // Jobs are secondary on this screen: keep the station visible.
          onError: (Object _) {},
        ),
      );
    }
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  void setCabinet(String id) => emit(state.copyWith(cabinetId: id));

  void setView(StationView v) => emit(state.copyWith(view: v));

  void setActivityFilter(ActivityFilter f) => emit(state.copyWith(activityFilter: f));

  /// Frees a reserved bay (an expired booking).
  Future<Result<Object?>> releaseHold(Bay b) =>
      _send(CommandType.releaseHold, cabinetId: b.cabinetId, bayNumber: b.number);

  Future<Result<Object?>> runStationCommand(StationCommand c) => _send(c.type);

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
