import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

/// Notification filter chips (SM 10).
enum NotificationFilter {
  all('All'),
  issue('Issues'),
  wo('Work orders'),
  esc('Escalations')
  ;

  const NotificationFilter(this.label);
  final String label;
}

/// Classifies a backend notification for the filter chips.
NotificationFilter notificationType(AppNotification n) {
  final title = n.title.toLowerCase();
  if (title.contains('escalat') || title.contains('overdue')) return NotificationFilter.esc;
  if ((n.deepLink ?? '').startsWith('/issues') || title.contains('issue') || title.contains('replied')) {
    return NotificationFilter.issue;
  }
  return NotificationFilter.wo;
}

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = LoadStatus.loading,
    this.items = const [],
    this.filter = NotificationFilter.all,
    this.error,
  });

  final LoadStatus status;
  final List<AppNotification> items;
  final NotificationFilter filter;
  final String? error;

  int get unread => items.where((n) => !n.read).length;

  List<AppNotification> get visible =>
      filter == NotificationFilter.all ? items : items.where((n) => notificationType(n) == filter).toList();

  NotificationsState copyWith({
    LoadStatus? status,
    List<AppNotification>? items,
    NotificationFilter? filter,
    String? error,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    filter: filter ?? this.filter,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, items, filter, error];
}

/// Live notification feed of the signed-in user (SM 10, both Account screens,
/// bell badges).
class NotificationsCubit extends Cubit<NotificationsState> with StreamSubscriptions {
  NotificationsCubit(this._repo) : super(const NotificationsState()) {
    _subscribe();
  }

  final NotificationRepository _repo;

  void _subscribe() {
    listenTo<List<AppNotification>>(
      _repo.watchNotifications(),
      (list) => emit(state.copyWith(status: LoadStatus.ready, items: list)),
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  void setFilter(NotificationFilter f) => emit(state.copyWith(filter: f));
  Future<void> markRead(String id) => _repo.markRead(id);
  Future<void> markAllRead() => _repo.markAllRead();
}
