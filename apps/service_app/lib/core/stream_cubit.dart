import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Helpers for cubits fed by repository streams: tracked subscriptions
/// (cancelled on close / retry) and safe emits after close.
mixin StreamSubscriptions<S> on Cubit<S> {
  final List<StreamSubscription<Object?>> _subs = [];

  void listenTo<T>(Stream<T> stream, void Function(T value) onData, {void Function(Object error)? onError}) {
    _subs.add(
      stream.listen(
        (v) {
          if (!isClosed) onData(v);
        },
        onError: (Object e) {
          if (!isClosed) onError?.call(e);
        },
      ),
    );
  }

  Future<void> cancelSubscriptions() async {
    final subs = List.of(_subs);
    _subs.clear();
    for (final s in subs) {
      await s.cancel();
    }
  }

  void safeEmit(S state) {
    if (!isClosed) emit(state);
  }

  @override
  Future<void> close() async {
    await cancelSubscriptions();
    return super.close();
  }
}

/// Human-readable message for a stream error.
String errorMessage(Object e) => e is Failure ? e.message : 'Something went wrong. Pull to refresh or try again.';
