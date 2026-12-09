import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../domain/activity_models.dart';
import '../../domain/activity_repository.dart';

class ActivityState extends Equatable {
  const ActivityState({
    this.period = ImpactPeriod.week,
    this.impactStatus = LoadStatus.loading,
    this.impact,
    this.impactError,
    this.tab = ActivityKind.swap,
    this.historyStatus = LoadStatus.loading,
    this.history = const [],
    this.historyError,
  });

  final ImpactPeriod period;
  final LoadStatus impactStatus;
  final ImpactStats? impact;
  final String? impactError;
  final ActivityKind tab;
  final LoadStatus historyStatus;
  final List<ActivityEntry> history;
  final String? historyError;

  ActivityState copyWith({
    ImpactPeriod? period,
    LoadStatus? impactStatus,
    ImpactStats? impact,
    String? impactError,
    ActivityKind? tab,
    LoadStatus? historyStatus,
    List<ActivityEntry>? history,
    String? historyError,
  }) => ActivityState(
    period: period ?? this.period,
    impactStatus: impactStatus ?? this.impactStatus,
    impact: impact ?? this.impact,
    impactError: impactError,
    tab: tab ?? this.tab,
    historyStatus: historyStatus ?? this.historyStatus,
    history: history ?? this.history,
    historyError: historyError,
  );

  @override
  List<Object?> get props => [period, impactStatus, impact, impactError, tab, historyStatus, history, historyError];
}

class ActivityCubit extends Cubit<ActivityState> {
  ActivityCubit(this._repo) : super(const ActivityState());
  final ActivityRepository _repo;

  Future<void> load() => Future.wait([loadImpact(), loadHistory()]);

  Future<void> loadImpact() async {
    emit(state.copyWith(impactStatus: LoadStatus.loading));
    final r = await _repo.impact(state.period);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(impactStatus: LoadStatus.failure, impactError: f.message)),
      (s) => emit(state.copyWith(impactStatus: LoadStatus.ready, impact: s)),
    );
  }

  Future<void> loadHistory() async {
    emit(state.copyWith(historyStatus: LoadStatus.loading));
    final r = await _repo.history(state.tab);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(historyStatus: LoadStatus.failure, historyError: f.message)),
      (list) => emit(state.copyWith(historyStatus: LoadStatus.ready, history: list)),
    );
  }

  Future<void> setPeriod(ImpactPeriod p) async {
    if (p == state.period) return;
    emit(state.copyWith(period: p));
    await loadImpact();
  }

  Future<void> setTab(ActivityKind k) async {
    if (k == state.tab) return;
    emit(state.copyWith(tab: k, history: const []));
    await loadHistory();
  }
}
