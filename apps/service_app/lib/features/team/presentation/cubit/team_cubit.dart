import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

/// Per-engineer numbers derived from the work orders (the backend has no
/// team-stats endpoint yet).
class EngineerStats extends Equatable {
  const EngineerStats({
    required this.open,
    required this.closed30d,
    this.avgRepairMinutes,
    this.currentJob,
    this.doneToday = 0,
    this.holdJob,
  });

  final int open;
  final int closed30d;
  final int? avgRepairMinutes;
  final WorkOrder? currentJob;

  /// Closed today (v2 "Jobs today" numerator).
  final int doneToday;

  /// An open job parked "On hold" (waiting for a part, etc.).
  final WorkOrder? holdJob;

  /// Jobs on the engineer's plate today: open plus finished today.
  int get jobsToday => open + doneToday;

  @override
  List<Object?> get props => [open, closed30d, avgRepairMinutes, currentJob, doneToday, holdJob];
}

/// v2 Team filter tabs.
enum TeamFilter {
  all('All'),
  working('Working'),
  hold('On hold'),
  off('Off')
  ;

  const TeamFilter(this.label);
  final String label;
}

class TeamState extends Equatable {
  const TeamState({
    this.status = LoadStatus.loading,
    this.engineers = const [],
    this.workOrders = const [],
    this.expandedId,
    this.collapsed = false,
    this.filter = TeamFilter.all,
    this.error,
  });

  final LoadStatus status;
  final List<Engineer> engineers;
  final List<WorkOrder> workOrders;

  /// Explicitly expanded card; null means "the first engineer" unless [collapsed].
  final String? expandedId;
  final bool collapsed;
  final TeamFilter filter;
  final String? error;

  String? get expanded => collapsed ? null : (expandedId ?? engineers.firstOrNull?.id);

  int count(EngineerAvailability a) => engineers.where((e) => e.availability == a).length;

  /// Which filter tab an engineer belongs to: off shift, parked on hold
  /// (nothing active, a job waiting), or working.
  TeamFilter groupOf(Engineer e) {
    if (e.availability == EngineerAvailability.offline) return TeamFilter.off;
    final mine = workOrders.where((w) => w.assigneeId == e.id);
    final active = mine.any((w) => w.status.isActiveForEngineer);
    if (!active && mine.any((w) => w.status == WorkOrderStatus.onHold)) return TeamFilter.hold;
    return TeamFilter.working;
  }

  int countFilter(TeamFilter f) =>
      f == TeamFilter.all ? engineers.length : engineers.where((e) => groupOf(e) == f).length;

  /// Engineers for the selected filter tab.
  List<Engineer> get visible =>
      filter == TeamFilter.all ? engineers : engineers.where((e) => groupOf(e) == filter).toList();

  EngineerStats statsFor(String engineerId, DateTime now) {
    final mine = workOrders.where((w) => w.assigneeId == engineerId).toList();
    final since = now.subtract(const Duration(days: 30));
    final closed = mine
        .where((w) => !w.status.isOpen && w.status != WorkOrderStatus.cancelled && w.createdAt.isAfter(since))
        .toList();
    final timed = mine.map((w) => w.resolution?.minutes).whereType<int>().toList();
    final today = DateTime(now.year, now.month, now.day);
    return EngineerStats(
      doneToday: closed.where((w) => !w.createdAt.isBefore(today)).length,
      holdJob: mine.where((w) => w.status == WorkOrderStatus.onHold).firstOrNull,
      open: mine.where((w) => w.status.isOpen).length,
      closed30d: closed.length,
      avgRepairMinutes: timed.isEmpty ? null : (timed.reduce((a, b) => a + b) / timed.length).round(),
      currentJob: mine.where((w) => w.status.isActiveForEngineer).firstOrNull,
    );
  }

  TeamState copyWith({
    LoadStatus? status,
    List<Engineer>? engineers,
    List<WorkOrder>? workOrders,
    String? expandedId,
    bool? collapsed,
    TeamFilter? filter,
    String? error,
  }) => TeamState(
    status: status ?? this.status,
    engineers: engineers ?? this.engineers,
    workOrders: workOrders ?? this.workOrders,
    expandedId: expandedId ?? this.expandedId,
    collapsed: collapsed ?? this.collapsed,
    filter: filter ?? this.filter,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, engineers, workOrders, expandedId, collapsed, filter, error];
}

/// SM 07 Team: live engineers + their work orders; one card expanded at a time.
class TeamCubit extends Cubit<TeamState> with StreamSubscriptions {
  TeamCubit(this._engineers, this._workOrders) : super(const TeamState()) {
    _subscribe();
  }

  final EngineerRepository _engineers;
  final WorkOrderRepository _workOrders;

  void _fail(Object e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e)));

  void _subscribe() {
    listenTo(
      _engineers.watchEngineers(),
      (v) => emit(state.copyWith(status: LoadStatus.ready, engineers: v)),
      onError: _fail,
    );
    listenTo(_workOrders.watchWorkOrders(), (v) => emit(state.copyWith(workOrders: v)), onError: _fail);
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  void setFilter(TeamFilter f) => emit(state.copyWith(filter: f));

  /// Tapping the expanded card collapses it; tapping another expands that one.
  void toggle(String id) => state.expanded == id
      ? emit(state.copyWith(collapsed: true))
      : emit(state.copyWith(expandedId: id, collapsed: false));
}
