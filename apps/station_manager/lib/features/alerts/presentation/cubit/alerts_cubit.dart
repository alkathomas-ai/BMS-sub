import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';

class AlertsState extends Equatable {
  const AlertsState({
    this.status = ViewStatus.loading,
<<<<<<< Updated upstream
    this.view = AlertsView.alerts,
=======
    this.woFilter = WoFilter.all,
>>>>>>> Stashed changes
    this.alerts = const [],
    this.workOrders = const [],
    this.issues = const [],
    this.stationCount = 0,
    this.error,
  });

  final ViewStatus status;

<<<<<<< Updated upstream
=======
  /// All · Open · Closed on the Work orders page.
  final WoFilter woFilter;

>>>>>>> Stashed changes
  /// Unresolved alerts, newest first.
  final List<Alert> alerts;
  final List<WorkOrder> workOrders;
  final List<Issue> issues;
  final int stationCount;
  final String? error;

  /// Open work orders first (newest first), then finished ones.
  List<WorkOrder> get sortedWorkOrders {
    int byDate(WorkOrder a, WorkOrder b) => b.createdAt.compareTo(a.createdAt);
    return [
      ...workOrders.where((w) => w.status.isOpen).toList()..sort(byDate),
      ...workOrders.where((w) => !w.status.isOpen).toList()..sort(byDate),
    ];
  }

  WorkOrder? workOrderFor(Alert a) {
    final issue = issueFor(a);
    final id = a.workOrderId ?? issue?.workOrderId;
    if (id != null) return workOrders.where((w) => w.id == id).firstOrNull;
    return issue == null ? null : workOrders.where((w) => w.issueId == issue.id).firstOrNull;
  }

  Issue? issueFor(Alert a) {
    if (a.issueId != null) return issues.where((i) => i.id == a.issueId).firstOrNull;
    return issues.where((i) => i.alertId == a.id).firstOrNull;
  }

  AlertsState copyWith({
    ViewStatus? status,
<<<<<<< Updated upstream
    AlertsView? view,
=======
    WoFilter? woFilter,
>>>>>>> Stashed changes
    List<Alert>? alerts,
    List<WorkOrder>? workOrders,
    List<Issue>? issues,
    int? stationCount,
    String? error,
  }) => AlertsState(
    status: status ?? this.status,
<<<<<<< Updated upstream
    view: view ?? this.view,
=======
    woFilter: woFilter ?? this.woFilter,
>>>>>>> Stashed changes
    alerts: alerts ?? this.alerts,
    workOrders: workOrders ?? this.workOrders,
    issues: issues ?? this.issues,
    stationCount: stationCount ?? this.stationCount,
    error: error,
  );

  @override
<<<<<<< Updated upstream
  List<Object?> get props => [status, view, alerts, workOrders, issues, stationCount, error];
=======
  List<Object?> get props => [status, woFilter, alerts, workOrders, issues, stationCount, error];
>>>>>>> Stashed changes
}

/// Live alerts plus the (read-only) work orders at the manager's stations.
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit({
    required AlertRepository alerts,
    required WorkOrderRepository workOrders,
    required IssueRepository issues,
    required StationRepository stations,
  }) : _alerts = alerts,
       _workOrders = workOrders,
       _issues = issues,
       _stations = stations,
       super(const AlertsState()) {
    _subscribe();
  }

  final AlertRepository _alerts;
  final WorkOrderRepository _workOrders;
  final IssueRepository _issues;
  final StationRepository _stations;
  final _subs = <StreamSubscription<Object?>>[];
  bool _alertsLoaded = false;
  bool _wosLoaded = false;

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _alertsLoaded = false;
    _wosLoaded = false;
    void fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load alerts.'));
    ViewStatus ready() => _alertsLoaded && _wosLoaded ? ViewStatus.ready : state.status;
    _subs
      ..clear()
      ..add(
        _alerts.watchAlerts().listen((l) {
          _alertsLoaded = true;
          final open = l.where((a) => !a.resolved).toList()..sort((a, b) => b.raisedAt.compareTo(a.raisedAt));
          emit(state.copyWith(alerts: open, status: ready()));
        }, onError: fail),
      )
      ..add(
        _workOrders.watchWorkOrders().listen((l) {
          _wosLoaded = true;
          emit(state.copyWith(workOrders: l, status: ready()));
        }, onError: fail),
      )
      ..add(_issues.watchIssues().listen((l) => emit(state.copyWith(issues: l)), onError: fail))
      ..add(_stations.watchStations().listen((l) => emit(state.copyWith(stationCount: l.length)), onError: fail));
  }

<<<<<<< Updated upstream
  void setView(AlertsView v) => emit(state.copyWith(view: v));
=======
  void setWoFilter(WoFilter f) => emit(state.copyWith(woFilter: f));
>>>>>>> Stashed changes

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
