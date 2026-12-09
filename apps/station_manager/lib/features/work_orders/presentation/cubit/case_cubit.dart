import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../domain/case_view.dart';

class CaseState extends Equatable {
  const CaseState({
    this.status = ViewStatus.loading,
    this.issue,
    this.workOrder,
    this.alert,
    this.messages = const [],
    this.busy = false,
    this.error,
    this.notice,
  });

  final ViewStatus status;
  final Issue? issue;
  final WorkOrder? workOrder;
  final Alert? alert;
  final List<ChatMessage> messages;

  /// A confirm / not-fixed request is in flight.
  final bool busy;

  /// Load error (status == error) or one-shot action error.
  final String? error;

  /// One-shot success message.
  final String? notice;

  CaseState copyWith({
    ViewStatus? status,
    Issue? issue,
    WorkOrder? workOrder,
    Alert? alert,
    List<ChatMessage>? messages,
    bool? busy,
    String? error,
    String? notice,
  }) => CaseState(
    status: status ?? this.status,
    issue: issue ?? this.issue,
    workOrder: workOrder ?? this.workOrder,
    alert: alert ?? this.alert,
    messages: messages ?? this.messages,
    busy: busy ?? this.busy,
    error: error,
    notice: notice,
  );

  @override
  List<Object?> get props => [status, issue, workOrder, alert, messages, busy, error, notice];
}

/// Follows one issue and the work order created from it (or a work order
/// directly), plus its thread for the timeline and message count.
class CaseCubit extends Cubit<CaseState> {
  CaseCubit({
    this.issueId,
    this.workOrderId,
    required IssueRepository issues,
    required WorkOrderRepository workOrders,
    required AlertRepository alerts,
    required MessageRepository messages,
    required this.serviceManager,
    required this.myUserId,
    required Clock clock,
  }) : assert(issueId != null || workOrderId != null, 'Pass an issue or work order id'),
       _issues = issues,
       _workOrders = workOrders,
       _alerts = alerts,
       _messages = messages,
       _clock = clock,
       super(const CaseState()) {
    _subscribe();
  }

  final String? issueId;
  final String? workOrderId;
  final String serviceManager;
  final String myUserId;
  final IssueRepository _issues;
  final WorkOrderRepository _workOrders;
  final AlertRepository _alerts;
  final MessageRepository _messages;
  final Clock _clock;

  final _subs = <StreamSubscription<Object?>>[];
  StreamSubscription<List<ChatMessage>>? _threadSub;
  String? _threadId;
  List<Issue>? _allIssues;
  List<WorkOrder>? _allWorkOrders;
  List<Alert> _allAlerts = const [];

  CaseView? get view {
    if (state.issue == null && state.workOrder == null) return null;
    return CaseView(
      issue: state.issue,
      workOrder: state.workOrder,
      messages: state.messages,
      alert: state.alert,
      serviceManager: serviceManager,
      myUserId: myUserId,
      now: _clock.now(),
    );
  }

  void _subscribe() {
    void fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load this work order.'));
    _subs
      ..add(_issues.watchIssues().listen((l) => _resolve(issues: l), onError: fail))
      ..add(_workOrders.watchWorkOrders().listen((l) => _resolve(workOrders: l), onError: fail))
      ..add(_alerts.watchAlerts().listen((l) => _resolve(alerts: l), onError: (Object _) {}));
  }

  void _resolve({List<Issue>? issues, List<WorkOrder>? workOrders, List<Alert>? alerts}) {
    _allIssues = issues ?? _allIssues;
    _allWorkOrders = workOrders ?? _allWorkOrders;
    _allAlerts = alerts ?? _allAlerts;
    final allI = _allIssues;
    final allW = _allWorkOrders;
    if (allI == null || allW == null) return;

    Issue? issue;
    WorkOrder? wo;
    if (workOrderId != null) {
      wo = allW.where((w) => w.id == workOrderId).firstOrNull;
      issue = wo?.issueId == null ? null : allI.where((i) => i.id == wo!.issueId).firstOrNull;
    } else {
      issue = allI.where((i) => i.id == issueId).firstOrNull;
      final woId = issue?.workOrderId;
      wo = woId == null ? null : allW.where((w) => w.id == woId).firstOrNull;
    }
    if (issue == null && wo == null) {
      emit(state.copyWith(status: ViewStatus.error, error: 'We couldn’t find this work order.'));
      return;
    }
    final alertId = issue?.alertId;
    final alert = alertId == null
        ? _allAlerts.where((a) => wo != null && a.workOrderId == wo.id).firstOrNull
        : _allAlerts.where((a) => a.id == alertId).firstOrNull;
    emit(
      CaseState(
        status: ViewStatus.ready,
        issue: issue,
        workOrder: wo,
        alert: alert,
        messages: state.messages,
        busy: state.busy,
      ),
    );
    _watchThread(wo?.threadId ?? issue?.threadId);
  }

  void _watchThread(String? threadId) {
    if (threadId == null || threadId == _threadId) return;
    _threadId = threadId;
    unawaited(_threadSub?.cancel());
    _threadSub = _messages
        .watchThread(threadId)
        .listen((m) => emit(state.copyWith(messages: m)), onError: (Object _) {});
  }

  void retry() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    emit(const CaseState());
    _subscribe();
  }

  Future<void> confirmResolution() => _act(
    _workOrders.confirmResolution,
    notice: 'Fix confirmed · the bay is back in service',
  );

  Future<void> reportNotFixed(String reason) => _act(
    (id) => _workOrders.reportNotFixed(id, reason),
    notice: 'Sent back to $serviceManager · the bay stays locked',
  );

  Future<void> _act(Future<Result<WorkOrder>> Function(String id) call, {required String notice}) async {
    final wo = state.workOrder;
    if (wo == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final r = await call(wo.id);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(busy: false, error: f.message)),
      (_) => emit(state.copyWith(busy: false, notice: notice)),
    );
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(_threadSub?.cancel());
    return super.close();
  }
}
