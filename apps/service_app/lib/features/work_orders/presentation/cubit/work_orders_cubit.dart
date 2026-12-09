import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../domain/wo_filters.dart';

class WorkOrdersState extends Equatable {
  const WorkOrdersState({
    this.status = LoadStatus.loading,
    this.items = const [],
    this.tab = WoTab.open,
    this.group,
    this.error,
  });

  final LoadStatus status;
  final List<WorkOrder> items;
  final WoTab tab;

  /// Open sub-filter (null = "All open").
  final String? group;
  final String? error;

  int count(WoTab t) => items.where((w) => t.includes(w.status)).length;
  Map<String, int> get groups => groupCounts(items);

  List<WorkOrder> get visible => sortForList(
    items.where((w) => tab.includes(w.status) && (group == null || groupOf(w.status) == group)),
  );

  String get listLabel {
    if (tab == WoTab.all) return 'All work orders';
    if (tab == WoTab.open && group != null) return '$group · open work orders';
    return '${tab.label} work orders';
  }

  WorkOrdersState copyWith({
    LoadStatus? status,
    List<WorkOrder>? items,
    WoTab? tab,
    String? Function()? group,
    String? error,
  }) => WorkOrdersState(
    status: status ?? this.status,
    items: items ?? this.items,
    tab: tab ?? this.tab,
    group: group == null ? this.group : group(),
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, items, tab, group, error];
}

/// SM 02 Work orders: live list with tab + sub-group filters.
class WorkOrdersCubit extends Cubit<WorkOrdersState> with StreamSubscriptions {
  WorkOrdersCubit(this._repo, {String? initialGroup})
    : super(
        WorkOrdersState(
          tab: initialGroup == WoTab.toVerify.label ? WoTab.toVerify : WoTab.open,
          group: openGroups.contains(initialGroup) ? initialGroup : null,
        ),
      ) {
    _subscribe();
  }

  final WorkOrderRepository _repo;

  void _subscribe() {
    listenTo(
      _repo.watchWorkOrders(),
      (items) => emit(state.copyWith(status: LoadStatus.ready, items: items)),
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  /// Selecting a tab resets the sub-filter.
  void setTab(WoTab tab) => emit(state.copyWith(tab: tab, group: () => null));

  void setGroup(String? group) => emit(state.copyWith(tab: WoTab.open, group: () => group));
}
