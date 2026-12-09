import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../../onboarding/data/onboarding_repository.dart';

class MyJobsState extends Equatable implements ActionState<MyJobsState> {
  const MyJobsState({
    this.status = LoadStatus.loading,
    this.jobs = const [],
    this.me,
    this.unread = 0,
    this.dismissed = const {},
    this.onboarding,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;

  /// The engineer's own work orders (the backend filters by assignee).
  final List<WorkOrder> jobs;
  final Engineer? me;
  final int unread;

  /// New-job sheets the engineer dismissed ("Later").
  final Set<String> dismissed;
  final OnboardingRequest? onboarding;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  EngineerAvailability get availability => me?.availability ?? EngineerAvailability.available;

  /// Open jobs for today: reopened first, then new, then active, soonest due.
  List<WorkOrder> get today {
    int rank(WorkOrderStatus s) => switch (s) {
      WorkOrderStatus.reopened => 0,
      WorkOrderStatus.assigned => 1,
      _ => 2,
    };
    final list =
        jobs
            .where(
              (w) => w.status.isOpen && w.status != WorkOrderStatus.resolved && w.status != WorkOrderStatus.escalated,
            )
            .toList()
          ..sort((a, b) {
            final r = rank(a.status).compareTo(rank(b.status));
            return r != 0 ? r : a.dueAt.compareTo(b.dueAt);
          });
    return list;
  }

  int get assignedCount => today.length;
  int get awaitingVerify => jobs.where((w) => w.status == WorkOrderStatus.resolved).length;

  /// Newest assigned job the engineer has not seen yet (new-job sheet).
  WorkOrder? get newJob {
    final list = jobs.where((w) => w.status == WorkOrderStatus.assigned && !dismissed.contains(w.id)).toList()
      ..sort((a, b) => _assignedAt(b).compareTo(_assignedAt(a)));
    return list.firstOrNull;
  }

  static DateTime _assignedAt(WorkOrder w) =>
      w.events.where((e) => e.title.contains('ssigned to')).lastOrNull?.at ?? w.createdAt;

  bool get hasSiteVisit =>
      onboarding != null &&
      !onboarding!.rejected &&
      onboarding!.stage == OnboardingStage.siteInspection &&
      onboarding!.siteEngineerId != null &&
      onboarding!.siteEngineerId == me?.id;

  bool get hasInstall =>
      onboarding != null &&
      onboarding!.stage == OnboardingStage.installation &&
      onboarding!.installEngineerId != null &&
      onboarding!.installEngineerId == me?.id;

  @override
  MyJobsState withAction({required bool busy, UiFeedback? feedback}) => copyWith(busy: busy, feedback: feedback);

  MyJobsState copyWith({
    LoadStatus? status,
    List<WorkOrder>? jobs,
    Engineer? me,
    int? unread,
    Set<String>? dismissed,
    OnboardingRequest? onboarding,
    bool? busy,
    UiFeedback? feedback,
    String? error,
  }) => MyJobsState(
    status: status ?? this.status,
    jobs: jobs ?? this.jobs,
    me: me ?? this.me,
    unread: unread ?? this.unread,
    dismissed: dismissed ?? this.dismissed,
    onboarding: onboarding ?? this.onboarding,
    busy: busy ?? this.busy,
    feedback: feedback ?? this.feedback,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, jobs, me, unread, dismissed, onboarding, busy, feedback, error];
}

/// SE 01 My jobs: own jobs, availability, new-job sheet, onboarding jobs.
class MyJobsCubit extends Cubit<MyJobsState> with StreamSubscriptions, ActionRunner<MyJobsState> {
  MyJobsCubit({
    required this.userId,
    required WorkOrderRepository workOrders,
    required EngineerRepository engineers,
    required NotificationRepository notifications,
    OnboardingRepository? onboarding,
  }) : _wo = workOrders,
       _eng = engineers,
       _notes = notifications,
       _onb = onboarding,
       super(const MyJobsState()) {
    _subscribe();
  }

  final String userId;
  final WorkOrderRepository _wo;
  final EngineerRepository _eng;
  final NotificationRepository _notes;
  final OnboardingRepository? _onb;

  void _subscribe() {
    listenTo<List<WorkOrder>>(
      _wo.watchWorkOrders(),
      (list) =>
          emit(state.copyWith(status: LoadStatus.ready, jobs: list.where((w) => w.assigneeId == userId).toList())),
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
    listenTo<List<Engineer>>(_eng.watchEngineers(), (list) {
      final me = list.where((e) => e.id == userId).firstOrNull;
      if (me != null) emit(state.copyWith(me: me));
    });
    listenTo<List<AppNotification>>(
      _notes.watchNotifications(),
      (list) => emit(state.copyWith(unread: list.where((n) => !n.read).length)),
    );
    final onb = _onb;
    if (onb != null) listenTo<OnboardingRequest>(onb.watch(), (r) => emit(state.copyWith(onboarding: r)));
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  /// "Available" / "Off shift" ("On job" is automatic and not selectable).
  Future<bool> setAvailability(EngineerAvailability a) async {
    if (a == EngineerAvailability.busy) return false;
    return await run(() => _eng.setAvailability(userId, a)) != null;
  }

  void dismissNewJob(String id) => emit(state.copyWith(dismissed: {...state.dismissed, id}));

  Future<WorkOrder?> accept(String id) async {
    dismissNewJob(id);
    return run(() => _wo.accept(id));
  }

  Future<WorkOrder?> decline(String id, String reason) {
    if (reason.trim().isEmpty) {
      toast('Add a reason for Vikram.');
      return Future.value();
    }
    dismissNewJob(id);
    return run(() => _wo.decline(id, reason.trim()), success: '$id declined · back to Vikram');
  }
}
