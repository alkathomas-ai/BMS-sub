import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../domain/wallet_models.dart';
import '../../domain/wallet_repository.dart';

class WalletState extends Equatable {
  const WalletState({this.status = LoadStatus.loading, this.wallet, this.busy = false, this.error, this.message});

  final LoadStatus status;
  final WalletSummary? wallet;
  final bool busy;
  final String? error;
  final UiMessage? message;

  WalletState copyWith({LoadStatus? status, WalletSummary? wallet, bool? busy, String? error, UiMessage? message}) =>
      WalletState(
        status: status ?? this.status,
        wallet: wallet ?? this.wallet,
        busy: busy ?? this.busy,
        error: error ?? this.error,
        message: message ?? this.message,
      );

  @override
  List<Object?> get props => [status, wallet, busy, error, message];
}

class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._repo) : super(const WalletState());
  final WalletRepository _repo;
  StreamSubscription<WalletSummary>? _sub;

  Future<void> load() async {
    _sub ??= _repo.watch().listen((w) {
      if (!isClosed) emit(state.copyWith(status: LoadStatus.ready, wallet: w));
    });
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _repo.wallet();
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (w) => emit(state.copyWith(status: LoadStatus.ready, wallet: w)),
    );
  }

  Future<bool> topUp(double amount, TopUpMethod method) async {
    final invalid = WalletRules.validateTopUp(amount);
    if (invalid != null) {
      emit(state.copyWith(message: uiMessage(invalid, error: true)));
      return false;
    }
    return _run(() => _repo.topUp(amount, method), 'Added ${BmsFormat.inr(amount)} to your wallet');
  }

  Future<bool> payDues() {
    final dues = state.wallet?.duesInr ?? 0;
    return _run(_repo.payDues, 'Dues paid · ${BmsFormat.inr(dues)} · swaps unlocked');
  }

  Future<bool> _run(Future<Result<WalletSummary>> Function() call, String success) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true));
    final r = await call();
    if (isClosed) return false;
    return r.fold(
      (f) {
        emit(state.copyWith(busy: false, message: uiMessage(f.message, error: true)));
        return false;
      },
      (w) {
        emit(state.copyWith(busy: false, wallet: w, status: LoadStatus.ready, message: uiMessage(success)));
        return true;
      },
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
