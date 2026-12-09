import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

/// SE 5-step progress labels.
const seSteps = ['Accept', 'Travel', 'Arrive', 'Repair', 'Resolve'];

/// Current SE step (0–5) for a status; 5 = everything done.
int seStepOf(WorkOrderStatus s) => switch (s) {
  WorkOrderStatus.assigned || WorkOrderStatus.reopened || WorkOrderStatus.unassigned => 0,
  WorkOrderStatus.accepted => 1,
  WorkOrderStatus.enRoute => 2,
  WorkOrderStatus.onSite || WorkOrderStatus.repairing || WorkOrderStatus.onHold || WorkOrderStatus.escalated => 3,
  _ => 5,
};

/// Engineer-facing chip label ("New", "Accepted", "En route", "On site" …).
String seLabel(WorkOrderStatus s) => s == WorkOrderStatus.confirmed ? 'Closed' : WorkOrderWorkflow.engineerLabel(s);

class JobDetailState extends Equatable implements ActionState<JobDetailState> {
  const JobDetailState({
    this.status = LoadStatus.loading,
    this.workOrder,
    this.found = true,
    this.station,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;
  final WorkOrder? workOrder;
  final bool found;

  /// Station of the job (bay readings, area).
  final Station? station;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  Bay? get bay {
    final a = workOrder?.asset;
    if (a == null || a.cabinetId == null || a.bayNumber == null) return null;
    return station?.bay(a.cabinetId!, a.bayNumber!);
  }

  int get step => workOrder == null ? 0 : seStepOf(workOrder!.status);

  bool can(WorkOrderAction a) => workOrder != null && WorkOrderWorkflow.can(workOrder!, a, UserRole.serviceEngineer);

  /// Job no longer editable by the engineer (resolved / closed / gone).
  bool get readOnly => workOrder == null || step == 5 || workOrder!.assigneeId == null;

  @override
  JobDetailState withAction({required bool busy, UiFeedback? feedback}) => JobDetailState(
    status: status,
    workOrder: workOrder,
    found: found,
    station: station,
    busy: busy,
    feedback: feedback,
    error: error,
  );

  JobDetailState copyWith({LoadStatus? status, WorkOrder? workOrder, bool? found, Station? station, String? error}) =>
      JobDetailState(
        status: status ?? this.status,
        workOrder: workOrder ?? this.workOrder,
        found: found ?? this.found,
        station: station ?? this.station,
        busy: busy,
        feedback: feedback,
        error: error ?? this.error,
      );

  @override
  List<Object?> get props => [status, workOrder, found, station, busy, feedback, error];
}

/// SE 02 Job detail: Accept → Travel → Arrive → (Start repair).
class JobDetailCubit extends Cubit<JobDetailState> with StreamSubscriptions, ActionRunner<JobDetailState> {
  JobDetailCubit(this.id, this._repo, [this._stations]) : super(const JobDetailState()) {
    _subscribe();
  }

  final String id;
  final WorkOrderRepository _repo;
  final StationRepository? _stations;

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
    final stations = _stations;
    if (stations != null) {
      listenTo<List<Station>>(stations.watchStations(), (list) {
        final sid = state.workOrder?.asset.stationId;
        final st = list.where((s) => s.id == sid).firstOrNull;
        if (st != null) emit(state.copyWith(station: st));
      });
    }
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  Future<WorkOrder?> accept() => run(() => _repo.accept(id));
  Future<WorkOrder?> startTravel() => run(() => _repo.startTravel(id));
  Future<WorkOrder?> arrive() => run(() => _repo.arrive(id));

  /// From On site: starts the repair. Already repairing / on hold: no-op.
  Future<WorkOrder?> startRepair() async {
    final wo = state.workOrder;
    if (wo != null && (wo.status == WorkOrderStatus.repairing || wo.status == WorkOrderStatus.onHold)) return wo;
    return run(() => _repo.startRepair(id));
  }

  Future<WorkOrder?> decline(String reason) {
    if (reason.trim().isEmpty) {
      toast('Add a reason for Vikram.');
      return Future.value();
    }
    return run(() => _repo.decline(id, reason.trim()));
  }

  /// Advances to the next step for the primary button.
  Future<WorkOrder?> advance() => switch (state.step) {
    0 => accept(),
    1 => startTravel(),
    2 => arrive(),
    _ => startRepair(),
  };
}
