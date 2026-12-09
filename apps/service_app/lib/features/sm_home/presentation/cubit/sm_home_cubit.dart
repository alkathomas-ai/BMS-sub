import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../../stations/presentation/cubit/stations_cubit.dart';
import '../../../work_orders/domain/wo_filters.dart';

/// One "Needs you now" row: either an open issue or a work order.
class AttentionItem extends Equatable {
  const AttentionItem.issue(Issue this.issue) : workOrder = null;
  const AttentionItem.workOrder(WorkOrder this.workOrder) : issue = null;
  final Issue? issue;
  final WorkOrder? workOrder;

  @override
  List<Object?> get props => [issue, workOrder];
}

class SmHomeState extends Equatable {
  const SmHomeState({
    this.status = LoadStatus.loading,
    this.workOrders = const [],
    this.issues = const [],
    this.stations = const [],
    this.engineers = const [],
    this.unread = 0,
    this.error,
  });

  final LoadStatus status;
  final List<WorkOrder> workOrders;
  final List<Issue> issues;
  final List<Station> stations;
  final List<Engineer> engineers;
  final int unread;
  final String? error;

  Map<String, int> get groups => groupCounts(workOrders);
  int get openCount => workOrders.where((w) => WoTab.open.includes(w.status)).length;
  List<WorkOrder> get toVerify => workOrders.where((w) => w.status == WorkOrderStatus.resolved).toList();

  /// Issues still waiting for the Service Manager.
  List<Issue> get openIssues => issues
      .where((i) => i.status == IssueStatus.open || i.status == IssueStatus.asked || i.status == IssueStatus.ready)
      .toList();

  /// Issues first, then unassigned / on-hold / escalated / resolved work by due time.
  List<AttentionItem> get needsYou {
    const wanted = {
      WorkOrderStatus.unassigned,
      WorkOrderStatus.onHold,
      WorkOrderStatus.escalated,
      WorkOrderStatus.resolved,
    };
    final wos = sortForList(workOrders.where((w) => wanted.contains(w.status)));
    return [
      for (final i in openIssues) AttentionItem.issue(i),
      for (final w in wos) AttentionItem.workOrder(w),
    ];
  }

  /// Stations with locked bays first.
  List<Station> get health => [...stations]..sort((a, b) => b.lockedCount.compareTo(a.lockedCount));
  int get stationsNeedingAttention => stations.where((s) => s.needsAttention).length;

  SmHomeState copyWith({
    LoadStatus? status,
    List<WorkOrder>? workOrders,
    List<Issue>? issues,
    List<Station>? stations,
    List<Engineer>? engineers,
    int? unread,
    String? error,
  }) => SmHomeState(
    status: status ?? this.status,
    workOrders: workOrders ?? this.workOrders,
    issues: issues ?? this.issues,
    stations: stations ?? this.stations,
    engineers: engineers ?? this.engineers,
    unread: unread ?? this.unread,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, workOrders, issues, stations, engineers, unread, error];
}

/// SM 01 Home dashboard (live).
class SmHomeCubit extends Cubit<SmHomeState> with StreamSubscriptions {
  SmHomeCubit({
    required WorkOrderRepository workOrders,
    required IssueRepository issues,
    required StationRepository stations,
    required EngineerRepository engineers,
    required NotificationRepository notifications,
  }) : _workOrders = workOrders,
       _issues = issues,
       _stations = stations,
       _engineers = engineers,
       _notifications = notifications,
       super(const SmHomeState()) {
    _subscribe();
  }

  final WorkOrderRepository _workOrders;
  final IssueRepository _issues;
  final StationRepository _stations;
  final EngineerRepository _engineers;
  final NotificationRepository _notifications;

  void _fail(Object e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e)));

  void _subscribe() {
    listenTo(
      _workOrders.watchWorkOrders(),
      (v) => emit(state.copyWith(status: LoadStatus.ready, workOrders: v)),
      onError: _fail,
    );
    listenTo(_issues.watchIssues(), (v) => emit(state.copyWith(issues: v)), onError: _fail);
    listenTo(_stations.watchStations(), (v) => emit(state.copyWith(stations: v)), onError: _fail);
    listenTo(_engineers.watchEngineers(), (v) => emit(state.copyWith(engineers: v)), onError: _fail);
    listenTo(
      _notifications.watchNotifications(),
      (v) => emit(state.copyWith(unread: v.where((n) => !n.read).length)),
      onError: _fail,
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }
}
