import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../domain/alert_display.dart';
import '../../domain/wo_display.dart';

enum AlertsView { alerts, workOrders }

class AlertsState extends Equatable {
  const AlertsState({
    this.status = ViewStatus.loading,
    this.view = AlertsView.alerts,
    this.woFilter = WoFilter.all,
    this.alerts = const [],
    this.workOrders = const [],
    this.issues = const [],
    this.stationCount = 0,
    this.error,
  });

  final ViewStatus status;
  final AlertsView view;

  /// All · Open · Closed on the Work orders tab.
  final WoFilter woFilter;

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

  /// [sortedWorkOrders] narrowed to [woFilter].
  List<WorkOrder> get filteredWorkOrders => sortedWorkOrders.where(woFilter.matches).toList();

  WoStats get woStats => WoStats.of(workOrders);

  Issue? issueForWorkOrder(WorkOrder w) {
    final byId = w.issueId == null ? null : issues.where((i) => i.id == w.issueId).firstOrNull;
    return byId ?? issues.where((i) => i.workOrderId == w.id).firstOrNull;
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
    AlertsView? view,
    WoFilter? woFilter,
    List<Alert>? alerts,
    List<WorkOrder>? workOrders,
    List<Issue>? issues,
    int? stationCount,
    String? error,
  }) => AlertsState(
    status: status ?? this.status,
    view: view ?? this.view,
    woFilter: woFilter ?? this.woFilter,
    alerts: alerts ?? this.alerts,
    workOrders: workOrders ?? this.workOrders,
    issues: issues ?? this.issues,
    stationCount: stationCount ?? this.stationCount,
    error: error,
  );

  @override
  List<Object?> get props => [status, view, woFilter, alerts, workOrders, issues, stationCount, error];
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
          // Door requests are never shown to the Station Manager (brief §4).
          final open = l.where((a) => !a.resolved && !isHiddenDoorAlert(a)).toList()
            ..sort((a, b) => b.raisedAt.compareTo(a.raisedAt));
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

  void setView(AlertsView v) {
    if (v != state.view) emit(state.copyWith(view: v));
  }

  void setWoFilter(WoFilter f) => emit(state.copyWith(woFilter: f));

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
