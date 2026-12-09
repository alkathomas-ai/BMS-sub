import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../data/onboarding_repository.dart';

class OnboardingState extends Equatable implements ActionState<OnboardingState> {
  const OnboardingState({this.status = LoadStatus.loading, this.request, this.busy = false, this.feedback, this.error});

  final LoadStatus status;
  final OnboardingRequest? request;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  @override
  OnboardingState withAction({required bool busy, UiFeedback? feedback}) =>
      OnboardingState(status: status, request: request, busy: busy, feedback: feedback, error: error);

  @override
  List<Object?> get props => [status, request, busy, feedback, error];
}

/// Station onboarding SR-0412 — shared by the SM review / assign screens and
/// the SE site-visit / installation jobs.
class OnboardingCubit extends Cubit<OnboardingState> with StreamSubscriptions, ActionRunner<OnboardingState> {
  OnboardingCubit(this._repo) : super(const OnboardingState()) {
    _subscribe();
  }

  final OnboardingRepository _repo;

  void _subscribe() {
    listenTo<OnboardingRequest>(
      _repo.watch(),
      (r) => emit(OnboardingState(status: LoadStatus.ready, request: r, busy: state.busy, feedback: state.feedback)),
      onError: (e) => emit(OnboardingState(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(const OnboardingState());
    _subscribe();
  }

  Future<bool> assignSite(String engineerId, String name) async =>
      await run(() => _repo.assignSiteInspection(engineerId, name)) != null;

  Future<bool> assignInstall(String engineerId, String name) async =>
      await run(() => _repo.assignInstallation(engineerId, name)) != null;

  Future<bool> approve() async => await run(_repo.approveSiteReport) != null;

  Future<bool> reject(String reason) async => await run(() => _repo.rejectSite(reason)) != null;

  Future<bool> submitSiteReport(SiteReport report) async => await run(() => _repo.submitSiteReport(report)) != null;

  Future<bool> handOver() async => await run(_repo.handOver) != null;
}
