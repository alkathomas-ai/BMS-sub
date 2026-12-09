import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';

enum NotificationFilter { all, workOrders, alerts, inventory }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = ViewStatus.loading,
    this.items = const [],
    this.filter = NotificationFilter.all,
    this.error,
  });

  final ViewStatus status;
  final List<AppNotification> items;
  final NotificationFilter filter;
  final String? error;

  int get unread => items.where((n) => !n.read).length;

  List<AppNotification> get visible => [
    for (final n in items)
      if (switch (filter) {
        NotificationFilter.all => true,
        NotificationFilter.workOrders => n.kind == NotificationKind.workOrder,
        NotificationFilter.alerts => n.kind == NotificationKind.alert,
        NotificationFilter.inventory => n.kind == NotificationKind.inventory,
      })
        n,
  ];

  NotificationsState copyWith({
    ViewStatus? status,
    List<AppNotification>? items,
    NotificationFilter? filter,
    String? error,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    filter: filter ?? this.filter,
    error: error,
  );

  @override
  List<Object?> get props => [status, items, filter, error];
}

/// App-wide inbox: one unread count drives the Stations bell, the Account
/// section and the Notifications screen (spec §3.15 inconsistency resolved).
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo) : super(const NotificationsState()) {
    _subscribe();
  }

  final NotificationRepository _repo;
  StreamSubscription<List<AppNotification>>? _sub;

  void _subscribe() {
    unawaited(_sub?.cancel());
    _sub = _repo.watchNotifications().listen(
      (items) {
        final sorted = [...items]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        emit(state.copyWith(status: ViewStatus.ready, items: sorted));
      },
      onError: (Object e) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load notifications.')),
    );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  void setFilter(NotificationFilter f) => emit(state.copyWith(filter: f));

  Future<void> markRead(String id) => _repo.markRead(id);

  Future<void> markAllRead() => _repo.markAllRead();

  @override
  Future<void> close() async {
    unawaited(_sub?.cancel());
    return super.close();
  }
}
