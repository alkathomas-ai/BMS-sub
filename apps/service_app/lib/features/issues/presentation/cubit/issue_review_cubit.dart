import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

class IssueReviewState extends Equatable implements ActionState<IssueReviewState> {
  const IssueReviewState({
    this.status = LoadStatus.loading,
    this.issue,
    this.found = true,
    this.messages = const [],
    this.returned = false,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;
  final Issue? issue;
  final bool found;

  /// Conversation bubbles (user messages, excluding the report note itself).
  final List<ChatMessage> messages;

  /// Set after this screen returned the issue (shows the result overlay).
  final bool returned;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  bool get canAct => issue != null && issue!.status != IssueStatus.converted && issue!.status != IssueStatus.returned;
  bool get canAsk => issue?.status == IssueStatus.open;
  bool get waitingForReply => issue?.status == IssueStatus.asked;

  @override
  IssueReviewState withAction({required bool busy, UiFeedback? feedback}) => copyWith(busy: busy, feedback: feedback);

  IssueReviewState copyWith({
    LoadStatus? status,
    Issue? issue,
    bool? found,
    List<ChatMessage>? messages,
    bool? returned,
    bool? busy,
    UiFeedback? feedback,
    String? error,
  }) => IssueReviewState(
    status: status ?? this.status,
    issue: issue ?? this.issue,
    found: found ?? this.found,
    messages: messages ?? this.messages,
    returned: returned ?? this.returned,
    busy: busy ?? this.busy,
    feedback: feedback ?? this.feedback,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, issue, found, messages, returned, busy, feedback, error];
}

/// SM 11 Issue review: thread with the reporter, ask / return / convert.
class IssueReviewCubit extends Cubit<IssueReviewState> with StreamSubscriptions, ActionRunner<IssueReviewState> {
  IssueReviewCubit(this.id, this._issues, this._messages) : super(const IssueReviewState()) {
    _subscribe();
  }

  final String id;
  final IssueRepository _issues;
  final MessageRepository _messages;
  String? _threadId;

  void _subscribe() {
    _threadId = null;
    listenTo<Issue?>(
      _issues.watchIssue(id),
      (i) {
        if (i == null) {
          emit(state.copyWith(status: LoadStatus.ready, found: false));
          return;
        }
        emit(state.copyWith(status: LoadStatus.ready, issue: i, found: true));
        if (_threadId == null && i.threadId != null) {
          _threadId = i.threadId;
          listenTo<List<ChatMessage>>(_messages.watchThread(i.threadId!), (list) {
            final issue = state.issue;
            emit(
              state.copyWith(
                messages: [
                  for (final m in list)
                    if (m.kind == MessageKind.user &&
                        !(issue != null && m.senderId == issue.reportedById && m.text == issue.note))
                      m,
                ],
              ),
            );
          });
        }
      },
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  Future<bool> ask(String question) async {
    if (question.trim().isEmpty) {
      toast('Type a question.');
      return false;
    }
    return await run(() => _issues.askQuestion(id, question.trim())) != null;
  }

  Future<bool> returnToReporter(String reason) async {
    if (reason.trim().isEmpty) {
      toast('Add a reason for the reporter.');
      return false;
    }
    final r = await run(() => _issues.returnToReporter(id, reason.trim()));
    if (r != null) emit(state.copyWith(returned: true));
    return r != null;
  }

  Future<WorkOrder?> convert(Priority priority) => run(() => _issues.convertToWorkOrder(id, priority: priority));
}
