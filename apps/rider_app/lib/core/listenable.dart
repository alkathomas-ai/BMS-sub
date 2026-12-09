import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts a stream (e.g. `AuthCubit.stream`) to a [Listenable] for
/// `GoRouter.refreshListenable`.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}
