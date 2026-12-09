import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

enum VerifyOutcome { closed, reopened, escalated }

class VerifyState extends Equatable implements ActionState<VerifyState> {
  const VerifyState({
    this.status = LoadStatus.loading,
    this.workOrder,
    this.found = true,
    this.checks = const {},
    this.outcome,
    this.reopenReason,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;
  final WorkOrder? workOrder;
  final bool found;

  /// Indices (0–3) of the ticked safety checks.
  final Set<int> checks;
  final VerifyOutcome? outcome;
  final String? reopenReason;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  bool get allChecked => checks.length == 4;

  /// The 4 safety checks; the last names the engineer (spec §7.2).
  List<String> get checkLabels => safetyChecksFor(workOrder?.assigneeName);

  @override
  VerifyState withAction({required bool busy, UiFeedback? feedback}) => copyWith(busy: busy, feedback: feedback);

  VerifyState copyWith({
    LoadStatus? status,
    WorkOrder? workOrder,
    bool? found,
    Set<int>? checks,
    VerifyOutcome? outcome,
    String? reopenReason,
    bool? busy,
    UiFeedback? feedback,
    String? error,
  }) => VerifyState(
    status: status ?? this.status,
    workOrder: workOrder ?? this.workOrder,
    found: found ?? this.found,
    checks: checks ?? this.checks,
    outcome: outcome ?? this.outcome,
    reopenReason: reopenReason ?? this.reopenReason,
    busy: busy ?? this.busy,
    feedback: feedback ?? this.feedback,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, workOrder, found, checks, outcome, reopenReason, busy, feedback, error];
}

List<String> safetyChecksFor(String? engineerName) {
  final first = (engineerName ?? '').split(' ').first;
  return [
    'Insulation and earthing within limits',
    'Temperatures normal under test charge',
    'Door lock cycles 5 times',
    first.isEmpty ? 'Engineer photos and notes reviewed' : '$first’s photos and notes reviewed',
  ];
}

/// Reopen reasons (VerifyStory sheet).
const reopenReasons = ['Still overheating in the charge test', 'Photos don’t show the new fan', 'Something else'];

/// SM 04 Verify and close.
class VerifyCubit extends Cubit<VerifyState> with StreamSubscriptions, ActionRunner<VerifyState> {
  VerifyCubit(this.id, this._repo) : super(const VerifyState()) {
    _subscribe();
  }

  final String id;
  final WorkOrderRepository _repo;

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
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  void toggle(int i) {
    final next = {...state.checks};
    if (!next.remove(i)) next.add(i);
    emit(state.copyWith(checks: next));
  }

  Future<bool> approve() async {
    if (!state.allChecked) {
      toast('Tick all 4 checks to close.');
      return false;
    }
    final labels = state.checkLabels;
    final wo = await run(() => _repo.approveAndClose(id, [for (final i in state.checks.toList()..sort()) labels[i]]));
    if (wo != null) emit(state.copyWith(outcome: VerifyOutcome.closed));
    return wo != null;
  }

  Future<bool> reopen(String reason) async {
    final wo = await run(() => _repo.reopen(id, reason));
    if (wo != null) emit(state.copyWith(outcome: VerifyOutcome.reopened, reopenReason: reason));
    return wo != null;
  }

  Future<bool> escalate(String reason) async {
    if (reason.trim().isEmpty) {
      toast('Add a reason for Kiran.');
      return false;
    }
    final wo = await run(() => _repo.escalate(id, reason.trim()));
    if (wo != null) emit(state.copyWith(outcome: VerifyOutcome.escalated));
    return wo != null;
  }
}
