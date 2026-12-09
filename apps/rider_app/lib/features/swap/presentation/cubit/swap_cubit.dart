import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../wallet/domain/wallet_repository.dart';
import '../../domain/swap_machine.dart';
import '../../domain/swap_models.dart';
import '../../domain/swap_repository.dart';

class SwapState extends Equatable {
  const SwapState({
    this.status = LoadStatus.loading,
    this.session,
    this.method = UnlockMethod.qr,
    this.busy = false,
    this.payingDues = false,
    this.error,
    this.message,
  });

  final LoadStatus status;
  final SwapSession? session;
  final UnlockMethod method;

  /// A cabinet command is in flight (buttons show a spinner).
  final bool busy;
  final bool payingDues;
  final String? error;
  final UiMessage? message;

  SwapStatus? get swapStatus => session?.status;
  int get step => SwapMachine.stepOf(session?.status ?? SwapStatus.intro);

  SwapState copyWith({
    LoadStatus? status,
    SwapSession? session,
    UnlockMethod? method,
    bool? busy,
    bool? payingDues,
    String? error,
    UiMessage? message,
  }) => SwapState(
    status: status ?? this.status,
    session: session ?? this.session,
    method: method ?? this.method,
    busy: busy ?? this.busy,
    payingDues: payingDues ?? this.payingDues,
    error: error ?? this.error,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [status, session, method, busy, payingDues, error, message];
}

/// Drives the swap flow screens 07a → 07i. The current [SwapStatus] decides
/// which screen is shown (see `SwapFlowScope`).
class SwapCubit extends Cubit<SwapState> {
  SwapCubit({required SwapRepository swaps, required WalletRepository wallet, required this.stationId})
    : _swaps = swaps,
      _wallet = wallet,
      super(const SwapState());

  final SwapRepository _swaps;
  final WalletRepository _wallet;
  final String stationId;
  StreamSubscription<SwapSession>? _checks;

  String? get _id => state.session?.id;

  Future<void> start({String? reservationId}) async {
    emit(const SwapState());
    final r = await _swaps.start(stationId: stationId, reservationId: reservationId);
    if (isClosed) return;
    r.fold(
      (f) => emit(SwapState(status: LoadStatus.failure, error: f.message)),
      (s) => emit(SwapState(status: LoadStatus.ready, session: s)),
    );
  }

  void _local(SwapStatus to) {
    final s = state.session;
    if (s == null || s.status == to) return;
    emit(state.copyWith(session: s.copyWith(status: to)));
  }

  /// 07a → 07a2.
  void beginScan() => _local(SwapStatus.scanning);

  void selectMethod(UnlockMethod m) => emit(state.copyWith(method: m));

  /// Back to "How it works" (allowed until the cabinet opens).
  void backToIntro() {
    final s = state.session;
    if (s == null) return;
    if (s.status == SwapStatus.scanning || SwapMachine.canTransition(s.status, SwapStatus.intro)) {
      unawaited(_checks?.cancel());
      _local(SwapStatus.intro);
    }
  }

  /// Cabinet scanned / card tapped / OTP entered → eligibility checks.
  Future<void> scan({String? code}) async {
    final id = _id;
    if (id == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final r = await _swaps.unlock(id, state.method, code: code);
    if (isClosed) return;
    switch (r) {
      case Err(:final failure):
        emit(state.copyWith(busy: false, message: uiMessage(failure.message, error: true)));
      case Ok(:final value):
        emit(state.copyWith(busy: false, session: value));
        _runChecks();
    }
  }

  void _runChecks() {
    final id = _id;
    if (id == null) return;
    unawaited(_checks?.cancel());
    _checks = _swaps
        .runChecks(id)
        .listen(
          (s) {
            if (!isClosed) emit(state.copyWith(session: s));
          },
          onError: (Object e) {
            if (isClosed) return;
            final msg = e is Failure ? e.message : 'We couldn’t reach the cabinet. Try again.';
            final s = state.session;
            emit(
              state.copyWith(
                session: s?.copyWith(status: SwapStatus.scanning),
                message: uiMessage(msg, error: true),
              ),
            );
          },
        );
  }

  /// 07c "Pay ₹455": settles dues from the wallet, then re-runs the checks.
  Future<void> payDuesAndRetry() async {
    if (state.payingDues) return;
    emit(state.copyWith(payingDues: true));
    final r = await _wallet.payDues();
    if (isClosed) return;
    switch (r) {
      case Err(:final failure):
        emit(state.copyWith(payingDues: false, message: uiMessage(failure.message, error: true)));
      case Ok():
        final dues = state.session?.duesInr ?? 0;
        emit(state.copyWith(payingDues: false, message: uiMessage('Dues paid · ${BmsFormat.inr(dues)}')));
        _runChecks();
    }
  }

  Future<void> _command(Future<Result<SwapSession>> Function(String id) call) async {
    final id = _id;
    if (id == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final r = await call(id);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(busy: false, message: uiMessage(f.message, error: true))),
      (s) => emit(state.copyWith(busy: false, session: s)),
    );
  }

  /// 07d → 07e (also "Try again" after a rejected pack).
  Future<void> openCabinet() => _command(_swaps.openCabinet);

  /// 07e → 07f, then waits for the cabinet's pack reading (→ 07g or rejected).
  Future<void> confirmReturn() async {
    await _command(_swaps.confirmReturn);
    if (state.session?.status != SwapStatus.verifyingPack) return;
    final r = await _swaps.awaitPackCheck(_id!);
    if (isClosed) return;
    r.fold(
      (f) => emit(
        state.copyWith(
          session: state.session!.copyWith(status: SwapStatus.returning),
          message: uiMessage(f.message, error: true),
        ),
      ),
      (s) => emit(state.copyWith(session: s)),
    );
  }

  /// 07g → 07h.
  Future<void> confirmPickup() => _command(_swaps.confirmPickup);

  /// 07h → 07i.
  Future<void> complete() => _command(_swaps.complete);

  /// Abandons the swap (only before a pack has been returned).
  Future<bool> cancel() async {
    final s = state.session;
    if (s == null) return true;
    if (!SwapMachine.canCancel(s.status) && s.status != SwapStatus.scanning) return false;
    await _checks?.cancel();
    await _command(_swaps.cancel);
    return state.session?.status == SwapStatus.cancelled;
  }

  @override
  Future<void> close() async {
    await _checks?.cancel();
    return super.close();
  }
}
