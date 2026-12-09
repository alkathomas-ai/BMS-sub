import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';

class ThreadState extends Equatable {
  const ThreadState({
    this.status = ViewStatus.loading,
    this.issue,
    this.workOrder,
    this.messages = const [],
    this.photoAttached = false,
    this.sending = false,
    this.error,
  });

  final ViewStatus status;
  final Issue? issue;
  final WorkOrder? workOrder;
  final List<ChatMessage> messages;
  final bool photoAttached;
  final bool sending;
  final String? error;

  String? get threadId => workOrder?.threadId ?? issue?.threadId;
  AssetRef? get asset => workOrder?.asset ?? issue?.asset;

  /// Replies while the issue is still being reviewed go through the issue,
  /// so the Service Manager's review moves on (A4 → A5).
  bool get repliesToIssue =>
      workOrder == null &&
      issue != null &&
      issue!.status != IssueStatus.converted &&
      issue!.status != IssueStatus.returned;

  ThreadState copyWith({
    ViewStatus? status,
    Issue? issue,
    WorkOrder? workOrder,
    List<ChatMessage>? messages,
    bool? photoAttached,
    bool? sending,
    String? error,
  }) => ThreadState(
    status: status ?? this.status,
    issue: issue ?? this.issue,
    workOrder: workOrder ?? this.workOrder,
    messages: messages ?? this.messages,
    photoAttached: photoAttached ?? this.photoAttached,
    sending: sending ?? this.sending,
    error: error,
  );

  @override
  List<Object?> get props => [status, issue, workOrder, messages, photoAttached, sending, error];
}

/// Chat thread for an issue / work order (Vikram · engineer · you).
class ThreadCubit extends Cubit<ThreadState> {
  ThreadCubit({
    this.issueId,
    this.workOrderId,
    required IssueRepository issues,
    required WorkOrderRepository workOrders,
    required MessageRepository messages,
  }) : assert(issueId != null || workOrderId != null, 'Pass an issue or work order id'),
       _issues = issues,
       _workOrders = workOrders,
       _messages = messages,
       super(const ThreadState()) {
    _subs
      ..add(_issues.watchIssues().listen((l) => _resolve(issues: l), onError: _fail))
      ..add(_workOrders.watchWorkOrders().listen((l) => _resolve(workOrders: l), onError: _fail));
  }

  final String? issueId;
  final String? workOrderId;
  final IssueRepository _issues;
  final WorkOrderRepository _workOrders;
  final MessageRepository _messages;
  final _subs = <StreamSubscription<Object?>>[];
  StreamSubscription<List<ChatMessage>>? _threadSub;
  String? _threadId;
  List<Issue>? _allIssues;
  List<WorkOrder>? _allWorkOrders;

  /// Name of the attached photo (stand-in until the camera picker exists).
  static const photoName = 'bay-photo.jpg';

  void _fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load messages.'));

  void _resolve({List<Issue>? issues, List<WorkOrder>? workOrders}) {
    _allIssues = issues ?? _allIssues;
    _allWorkOrders = workOrders ?? _allWorkOrders;
    final allI = _allIssues;
    final allW = _allWorkOrders;
    if (allI == null || allW == null) return;
    WorkOrder? wo;
    Issue? issue;
    if (workOrderId != null) {
      wo = allW.where((w) => w.id == workOrderId).firstOrNull;
      issue = wo?.issueId == null ? null : allI.where((i) => i.id == wo!.issueId).firstOrNull;
    } else {
      issue = allI.where((i) => i.id == issueId).firstOrNull;
      wo = issue?.workOrderId == null ? null : allW.where((w) => w.id == issue!.workOrderId).firstOrNull;
    }
    final threadId = wo?.threadId ?? issue?.threadId;
    if (threadId == null) {
      emit(state.copyWith(status: ViewStatus.error, error: 'This conversation isn’t available.'));
      return;
    }
    emit(
      ThreadState(
        status: state.status == ViewStatus.error ? ViewStatus.loading : state.status,
        issue: issue,
        workOrder: wo,
        messages: state.messages,
        photoAttached: state.photoAttached,
        sending: state.sending,
      ),
    );
    if (threadId != _threadId) {
      _threadId = threadId;
      unawaited(_threadSub?.cancel());
      _threadSub = _messages
          .watchThread(threadId)
          .listen(
            (m) => emit(state.copyWith(status: ViewStatus.ready, messages: m)),
            onError: _fail,
          );
    }
  }

  void togglePhoto() => emit(state.copyWith(photoAttached: !state.photoAttached));

  /// Sends [text] (and the attached photo). Returns true when sent.
  Future<bool> send(String text) async {
    final body = text.trim();
    if ((body.isEmpty && !state.photoAttached) || state.sending) return false;
    final photo = state.photoAttached ? photoName : null;
    emit(state.copyWith(sending: true));
    final Result<Object> r;
    if (state.repliesToIssue) {
      r = await _issues.reply(state.issue!.id, body, photo: photo);
    } else {
      r = await _messages.send(state.threadId!, body, photo: photo);
    }
    if (isClosed) return false;
    return r.fold(
      (f) {
        emit(state.copyWith(sending: false, error: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(sending: false, photoAttached: false));
        return true;
      },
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
