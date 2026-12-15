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

/// Bays hotter than this are flagged on the bay cards (°C).
const kBayHotC = 45.0;

class StationDetailState extends Equatable {
  const StationDetailState({
    this.status = ViewStatus.loading,
    this.station,
    this.alerts = const [],
    this.workOrders = const [],
    this.cabinetId,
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
  final String? error;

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
    String? error,
  }) => StationDetailState(
    status: status ?? this.status,
    station: station ?? this.station,
    alerts: alerts ?? this.alerts,
    workOrders: workOrders ?? this.workOrders,
    cabinetId: cabinetId ?? this.cabinetId,
    error: error,
  );

  @override
  List<Object?> get props => [status, station, alerts, workOrders, cabinetId, error];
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
