import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../data/van_stock_repository.dart';

class VanStockState extends Equatable implements ActionState<VanStockState> {
  const VanStockState({this.status = LoadStatus.loading, this.stock, this.busy = false, this.feedback, this.error});

  final LoadStatus status;
  final VanStock? stock;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  @override
  VanStockState withAction({required bool busy, UiFeedback? feedback}) =>
      VanStockState(status: status, stock: stock, busy: busy, feedback: feedback, error: error);

  @override
  List<Object?> get props => [status, stock, busy, feedback, error];
}

/// SE 06 Van stock (behind SHOW_VAN_STOCK).
class VanStockCubit extends Cubit<VanStockState> with StreamSubscriptions, ActionRunner<VanStockState> {
  VanStockCubit(this._repo) : super(const VanStockState()) {
    _subscribe();
  }

  final VanStockRepository _repo;

  void _subscribe() {
    listenTo<VanStock>(
      _repo.watch(),
      (v) => emit(VanStockState(status: LoadStatus.ready, stock: v, busy: state.busy, feedback: state.feedback)),
      onError: (e) => emit(VanStockState(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(const VanStockState());
    _subscribe();
  }

  Future<bool> requestRestock() async => await run(_repo.requestRestock) != null;
}
