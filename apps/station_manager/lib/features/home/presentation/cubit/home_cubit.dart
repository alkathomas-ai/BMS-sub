import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = ViewStatus.loading,
    this.stations = const [],
    this.workOrders = const [],
    this.issues = const [],
    this.swaps = const [],
    this.unread = 0,
    this.error,
  });

  final ViewStatus status;
  final List<Station> stations;
  final List<WorkOrder> workOrders;
  final List<Issue> issues;

  /// Today's swaps across my stations.
  final List<SwapRecord> swaps;

  /// Unread notifications (bell badge).
  final int unread;
  final String? error;

  /// Totals are always the sum of the station figures, so Home and the
  /// Stations tab agree.
  int get ready => stations.fold(0, (a, s) => a + s.ready);
  int get charging => stations.fold(0, (a, s) => a + s.charging);
  int get faulted => stations.fold(0, (a, s) => a + s.faulted);
  int get empty => stations.fold(0, (a, s) => a + s.empty);

  /// Packs on the Batteries card: ready + charging + faulted.
  int get packs => ready + charging + faulted;

  /// Swaps today. Always the sum of `Station.swapsToday` (the same figure
  /// as the Stations tab); [swaps] is only a sample of recent records.
  int get swapsToday => stations.fold(0, (a, s) => a + s.swapsToday);

  /// Work orders still moving (not confirmed or cancelled), newest first.
  List<WorkOrder> get liveWorkOrders => [
    for (final w in workOrders)
      if (w.status != WorkOrderStatus.confirmed && w.status != WorkOrderStatus.cancelled) w,
  ];

  HomeState copyWith({
    ViewStatus? status,
    List<Station>? stations,
    List<WorkOrder>? workOrders,
    List<Issue>? issues,
    List<SwapRecord>? swaps,
    int? unread,
    String? error,
  }) => HomeState(
    status: status ?? this.status,
    stations: stations ?? this.stations,
    workOrders: workOrders ?? this.workOrders,
    issues: issues ?? this.issues,
    swaps: swaps ?? this.swaps,
    unread: unread ?? this.unread,
    error: error,
  );

  @override
  List<Object?> get props => [status, stations, workOrders, issues, swaps, unread, error];
}

/// Home dashboard: stations, live work orders, today's swaps, unread count.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required StationRepository stations,
    required WorkOrderRepository workOrders,
    required IssueRepository issues,
    required NotificationRepository notifications,
  }) : _stations = stations,
       _workOrders = workOrders,
       _issues = issues,
       _notifications = notifications,
       super(const HomeState()) {
    _subscribe();
  }

  final StationRepository _stations;
  final WorkOrderRepository _workOrders;
  final IssueRepository _issues;
  final NotificationRepository _notifications;
  final _subs = <StreamSubscription<Object?>>[];

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs
      ..clear()
      ..add(
        _stations.watchStations().listen(
          (list) => emit(state.copyWith(status: ViewStatus.ready, stations: list)),
          onError: (Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load your stations.')),
        ),
      )
      ..add(_workOrders.watchWorkOrders().listen((l) => emit(state.copyWith(workOrders: l)), onError: (Object _) {}))
      ..add(_issues.watchIssues().listen((l) => emit(state.copyWith(issues: l)), onError: (Object _) {}))
      ..add(_stations.watchSwapsToday().listen((l) => emit(state.copyWith(swaps: l)), onError: (Object _) {}))
      ..add(
        _notifications.watchNotifications().listen(
          (l) => emit(state.copyWith(unread: l.where((n) => !n.read).length)),
          onError: (Object _) {},
        ),
      );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
