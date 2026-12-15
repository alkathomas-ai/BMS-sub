import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../data/command_log.dart';
import '../../domain/bay_command.dart';
import '../../domain/bay_view.dart';

class BayControlState extends Equatable {
  const BayControlState({
    this.status = ViewStatus.loading,
    this.station,
    this.workOrders = const [],
    this.issues = const [],
    this.swaps = const [],
    this.error,
  });

  final ViewStatus status;
  final Station? station;
  final List<WorkOrder> workOrders;
  final List<Issue> issues;

  /// Today's swaps at the station (filtered to the bay in [BayControlCubit.view]).
  final List<SwapRecord> swaps;
  final String? error;

  BayControlState copyWith({
    ViewStatus? status,
    Station? station,
    List<WorkOrder>? workOrders,
    List<Issue>? issues,
    List<SwapRecord>? swaps,
    String? error,
  }) => BayControlState(
    status: status ?? this.status,
    station: station ?? this.station,
    workOrders: workOrders ?? this.workOrders,
    issues: issues ?? this.issues,
    swaps: swaps ?? this.swaps,
    error: error,
  );

  @override
  List<Object?> get props => [status, station, workOrders, issues, swaps, error];
}

/// One bay: live bay + pack, linked issue / work order, today's swaps and
/// remote commands. The Station Manager never opens the bay door (brief §4).
class BayControlCubit extends Cubit<BayControlState> {
  BayControlCubit({
    required this.stationId,
    required this.cabinetId,
    required this.bayNumber,
    required StationRepository stations,
    required WorkOrderRepository workOrders,
    required IssueRepository issues,
    required CommandLog log,
    required this.serviceManager,
    required Clock clock,
  }) : _stations = stations,
       _workOrders = workOrders,
       _issues = issues,
       _log = log,
       _clock = clock,
       super(const BayControlState()) {
    _subscribe();
  }

  final String stationId;
  final String cabinetId;
  final int bayNumber;
  final String serviceManager;
  final StationRepository _stations;
  final WorkOrderRepository _workOrders;
  final IssueRepository _issues;
  final CommandLog _log;
  final Clock _clock;
  final _subs = <StreamSubscription<Object?>>[];

  /// Derived view, or null until the bay is known.
  BayView? get view {
    final s = state.station;
    final b = s?.bay(cabinetId, bayNumber);
    if (s == null || b == null) return null;
    bool mine(AssetRef a) => isBayAsset(a, stationId, cabinetId, bayNumber);
    final wo = b.workOrderId == null
        ? _latest(state.workOrders.where((w) => mine(w.asset)), (w) => w.createdAt)
        : state.workOrders.where((w) => w.id == b.workOrderId).firstOrNull;
    final issue = _latest(
      state.issues.where((i) => mine(i.asset) && i.status != IssueStatus.returned),
      (i) => i.createdAt,
    );
    final label = b.label;
    return BayView(
      station: s,
      bay: b,
      workOrder: wo,
      issue: issue,
      serviceManager: serviceManager,
      now: _clock.now(),
      bayWorkOrders: state.workOrders.where((w) => mine(w.asset)).toList(),
      // Swap records carry the bay as a label ("C1 · Bay 4") when known.
      swaps: [
        for (final w in state.swaps)
          if (w.bayLabel == label) w,
      ]..sort((a, b) => b.at.compareTo(a.at)),
    );
  }

  static T? _latest<T>(Iterable<T> items, DateTime Function(T) at) {
    T? best;
    for (final i in items) {
      if (best == null || at(i).isAfter(at(best))) best = i;
    }
    return best;
  }

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    void fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load this bay.'));
    _subs
      ..clear()
      ..add(
        _stations.watchStations().listen((list) {
          final s = list.where((x) => x.id == stationId).firstOrNull;
          if (s == null || s.bay(cabinetId, bayNumber) == null) {
            emit(state.copyWith(status: ViewStatus.error, error: 'This bay isn’t one of your stations.'));
          } else {
            emit(state.copyWith(status: ViewStatus.ready, station: s));
          }
        }, onError: fail),
      )
      ..add(_workOrders.watchWorkOrders().listen((l) => emit(state.copyWith(workOrders: l)), onError: fail))
      ..add(_issues.watchIssues().listen((l) => emit(state.copyWith(issues: l)), onError: fail))
      // Recent swaps are secondary: a failure leaves the list empty.
      ..add(
        _stations
            .watchSwapsToday(stationId: stationId)
            .listen((l) => emit(state.copyWith(swaps: l)), onError: (Object _) {}),
      );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  /// Sends [c] to this bay's controller (used by the command sheet).
  Future<Result<Object?>> run(BayCommand c) async {
    final r = await _stations.sendCommand(
      type: c.type,
      stationId: stationId,
      cabinetId: cabinetId,
      bayNumber: bayNumber,
    );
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
