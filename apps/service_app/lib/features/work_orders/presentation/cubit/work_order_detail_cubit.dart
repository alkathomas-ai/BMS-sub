import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

class WorkOrderDetailState extends Equatable implements ActionState<WorkOrderDetailState> {
  const WorkOrderDetailState({
    this.status = LoadStatus.loading,
    this.workOrder,
    this.found = true,
    this.engineers = const [],
    this.selectedEngineerId,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;
  final WorkOrder? workOrder;
  final bool found;

  /// Team, nearest first.
  final List<Engineer> engineers;
  final String? selectedEngineerId;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  Engineer? get selected => engineers.where((e) => e.id == selectedEngineerId).firstOrNull;

  /// "BEST FIT": nearest engineer who is free.
  String? get bestFitId => engineers.where((e) => e.availability == EngineerAvailability.available).firstOrNull?.id;

  bool can(WorkOrderAction a) => workOrder != null && WorkOrderWorkflow.can(workOrder!, a, UserRole.serviceManager);

  @override
  WorkOrderDetailState withAction({required bool busy, UiFeedback? feedback}) =>
      copyWith(busy: busy, feedback: feedback);

  WorkOrderDetailState copyWith({
    LoadStatus? status,
    WorkOrder? workOrder,
    bool? found,
    List<Engineer>? engineers,
    String? selectedEngineerId,
    bool? busy,
    UiFeedback? feedback,
    String? error,
  }) => WorkOrderDetailState(
    status: status ?? this.status,
    workOrder: workOrder ?? this.workOrder,
    found: found ?? this.found,
    engineers: engineers ?? this.engineers,
    selectedEngineerId: selectedEngineerId ?? this.selectedEngineerId,
    busy: busy ?? this.busy,
    feedback: feedback ?? this.feedback,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, workOrder, found, engineers, selectedEngineerId, busy, feedback, error];
}

/// SM 03 Work order detail + SM 01a Assign engineer: live work order and
/// team, and the Service Manager's actions (assign, reassign, priority,
/// escalate, order part). Rules come from [WorkOrderWorkflow].
class WorkOrderDetailCubit extends Cubit<WorkOrderDetailState>
    with StreamSubscriptions, ActionRunner<WorkOrderDetailState> {
  WorkOrderDetailCubit(this.id, this._repo, this._engineers) : super(const WorkOrderDetailState()) {
    _subscribe();
  }

  final String id;
  final WorkOrderRepository _repo;
  final EngineerRepository _engineers;

  void _subscribe() {
    listenTo<WorkOrder?>(
      _repo.watchWorkOrder(id),
      (wo) => emit(
        wo == null
            ? state.copyWith(status: LoadStatus.ready, found: false)
            : state.copyWith(status: LoadStatus.ready, workOrder: wo, found: true),
      ),
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
    listenTo<List<Engineer>>(_engineers.watchEngineers(), (list) {
      final sorted = [...list]..sort((a, b) => (a.distanceKm ?? 99).compareTo(b.distanceKm ?? 99));
      final keep = sorted.any(
        (e) => e.id == state.selectedEngineerId && e.availability != EngineerAvailability.offline,
      );
      var next = state.copyWith(engineers: sorted);
      if (!keep) {
        final def =
            next.bestFitId ?? sorted.where((e) => e.availability != EngineerAvailability.offline).firstOrNull?.id;
        next = WorkOrderDetailState(
          status: next.status,
          workOrder: next.workOrder,
          found: next.found,
          engineers: sorted,
          selectedEngineerId: def,
          busy: next.busy,
          feedback: next.feedback,
          error: next.error,
        );
      }
      emit(next);
    });
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  /// Off-shift engineers cannot be picked; busy ones can.
  void select(String engineerId) {
    final e = state.engineers.where((x) => x.id == engineerId).firstOrNull;
    if (e == null || e.availability == EngineerAvailability.offline) return;
    emit(state.copyWith(selectedEngineerId: engineerId));
  }

  Future<WorkOrder?> assign([String? engineerId]) {
    final eid = engineerId ?? state.selectedEngineerId;
    if (eid == null) {
      toast('Pick an engineer first.');
      return Future.value();
    }
    return run(() => _repo.assign(id, eid));
  }

  Future<WorkOrder?> reassign(String engineerId) {
    final current = state.workOrder?.assigneeId;
    if (engineerId == current) {
      toast('Pick a different engineer.');
      return Future.value();
    }
    final name = state.engineers.where((e) => e.id == engineerId).firstOrNull?.name ?? 'the new engineer';
    return run(() => _repo.reassign(id, engineerId), success: 'Reassigned to ${name.split(' ').first}');
  }

  Future<WorkOrder?> changePriority(Priority p) =>
      run(() => _repo.changePriority(id, p), success: 'Priority set to ${p.label}');

  Future<WorkOrder?> escalate(String reason) {
    if (reason.trim().isEmpty) {
      toast('Add a reason for Kiran.');
      return Future.value();
    }
    return run(() => _repo.escalate(id, reason.trim()));
  }

  Future<WorkOrder?> orderPart() => run(() => _repo.orderPart(id));
}
