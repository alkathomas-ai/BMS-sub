import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

/// Per-engineer numbers derived from the work orders (the backend has no
/// team-stats endpoint yet).
class EngineerStats extends Equatable {
  const EngineerStats({required this.open, required this.closed30d, this.avgRepairMinutes, this.currentJob});

  final int open;
  final int closed30d;
  final int? avgRepairMinutes;
  final WorkOrder? currentJob;

  @override
  List<Object?> get props => [open, closed30d, avgRepairMinutes, currentJob];
}

class TeamState extends Equatable {
  const TeamState({
    this.status = LoadStatus.loading,
    this.engineers = const [],
    this.workOrders = const [],
    this.expandedId,
    this.collapsed = false,
    this.error,
  });

  final LoadStatus status;
  final List<Engineer> engineers;
  final List<WorkOrder> workOrders;

  /// Explicitly expanded card; null means "the first engineer" unless [collapsed].
  final String? expandedId;
  final bool collapsed;
  final String? error;

  String? get expanded => collapsed ? null : (expandedId ?? engineers.firstOrNull?.id);

  int count(EngineerAvailability a) => engineers.where((e) => e.availability == a).length;

  EngineerStats statsFor(String engineerId, DateTime now) {
    final mine = workOrders.where((w) => w.assigneeId == engineerId).toList();
    final since = now.subtract(const Duration(days: 30));
    final closed = mine
        .where((w) => !w.status.isOpen && w.status != WorkOrderStatus.cancelled && w.createdAt.isAfter(since))
        .toList();
    final timed = mine.map((w) => w.resolution?.minutes).whereType<int>().toList();
    return EngineerStats(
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
    String? error,
  }) => TeamState(
    status: status ?? this.status,
    engineers: engineers ?? this.engineers,
    workOrders: workOrders ?? this.workOrders,
    expandedId: expandedId ?? this.expandedId,
    collapsed: collapsed ?? this.collapsed,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, engineers, workOrders, expandedId, collapsed, error];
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

  /// Tapping the expanded card collapses it; tapping another expands that one.
  void toggle(String id) => state.expanded == id
      ? emit(state.copyWith(collapsed: true))
      : emit(state.copyWith(expandedId: id, collapsed: false));
}
