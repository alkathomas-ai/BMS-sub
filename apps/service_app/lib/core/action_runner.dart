import 'package:bms_core/bms_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'ui_feedback.dart';

/// States that carry a busy flag and one-shot toast feedback.
abstract interface class ActionState<S> {
  bool get busy;
  UiFeedback? get feedback;
  S withAction({required bool busy, UiFeedback? feedback});
}

/// Runs repository commands: toggles `busy`, turns `Err` into a toast
/// (conflicts such as "WO-1042 is accepted now…" surface here).
mixin ActionRunner<S extends ActionState<S>> on Cubit<S> {
  UiFeedback _next(String message) => (state.feedback ?? const UiFeedback('', 0)).next(message);

  /// Emits a toast message.
  void toast(String message) {
    if (!isClosed) emit(state.withAction(busy: state.busy, feedback: _next(message)));
  }

  Future<T?> run<T>(Future<Result<T>> Function() call, {String? success}) async {
    if (state.busy) return null;
    emit(state.withAction(busy: true, feedback: state.feedback));
    final r = await call();
    if (isClosed) return r.valueOrNull;
    return r.fold(
      (f) {
        emit(state.withAction(busy: false, feedback: _next(f.message)));
        return null;
      },
      (v) {
        emit(state.withAction(busy: false, feedback: success == null ? state.feedback : _next(success)));
        return v;
      },
    );
  }
}
