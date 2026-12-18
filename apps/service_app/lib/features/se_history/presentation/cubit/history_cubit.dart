import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

class HistoryState extends Equatable {
  const HistoryState({this.status = LoadStatus.loading, this.jobs = const [], this.error});

  final LoadStatus status;
  final List<WorkOrder> jobs;
  final String? error;

  static bool _done(WorkOrderStatus s) =>
      s == WorkOrderStatus.closed || s == WorkOrderStatus.confirmed || s == WorkOrderStatus.cancelled;

  static bool _wasReopened(WorkOrder w) =>
      w.status == WorkOrderStatus.reopened || w.events.any((e) => e.title.startsWith('Reopened'));

  /// Past jobs: awaiting verify, closed and reopened, newest first.
  List<WorkOrder> get past {
    final list =
        jobs
            .where(
              (w) => w.status == WorkOrderStatus.resolved || _done(w.status) || w.status == WorkOrderStatus.reopened,
            )
            .toList()
          ..sort((a, b) => finishedAt(b).compareTo(finishedAt(a)));
    return list;
  }

  int get completed => jobs.where((w) => _done(w.status)).length;
  int get reopened => jobs.where(_wasReopened).length;

  /// Average time to repair in minutes (0 when nothing resolved yet).
  int get avgMinutes {
    final m = [for (final w in jobs) ?w.resolution?.minutes];
    if (m.isEmpty) return 0;
    return (m.reduce((a, b) => a + b) / m.length).round();
  }

  /// Jobs this engineer fixed (a resolution was recorded).
  int get fixed => jobs.where((w) => w.resolution != null).length;

  /// Share of fixed jobs never reopened, 0-100 (0 when nothing is fixed).
  int get firstTimePercent {
    final f = fixed;
    if (f == 0) return 0;
    return ((f - reopened).clamp(0, f) * 100 / f).round();
  }

  /// Resolutions per day for the last [days] days (oldest first).
  List<int> perDay(DateTime now, {int days = 15}) {
    final today = DateTime(now.year, now.month, now.day);
    final counts = List.filled(days, 0);
    for (final w in jobs.where((w) => w.resolution != null)) {
      final at = finishedAt(w);
      final d = today.difference(DateTime(at.year, at.month, at.day)).inDays;
      if (d >= 0 && d < days) counts[days - 1 - d]++;
    }
    return counts;
  }

  static DateTime finishedAt(WorkOrder w) =>
      w.events.where((e) => e.title == 'Marked resolved').lastOrNull?.at ??
      (w.events.isEmpty ? w.createdAt : w.events.last.at);

  @override
  List<Object?> get props => [status, jobs, error];
}

/// SE 05 History: the engineer's own past jobs and 30-day stats.
class HistoryCubit extends Cubit<HistoryState> with StreamSubscriptions {
  HistoryCubit(this._repo, {required this.userId}) : super(const HistoryState()) {
    _subscribe();
  }

  final WorkOrderRepository _repo;
  final String userId;

  void _subscribe() {
    listenTo<List<WorkOrder>>(
      _repo.watchWorkOrders(),
      (list) => emit(HistoryState(status: LoadStatus.ready, jobs: list.where((w) => w.assigneeId == userId).toList())),
      onError: (e) => emit(HistoryState(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(const HistoryState());
    _subscribe();
  }
}
