import 'dart:async';

import 'package:bms_realtime/bms_realtime.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Realtime link state for "Live · connected" / "Reconnecting…".
class ConnectionCubit extends Cubit<RealtimeConnection> {
  ConnectionCubit(RealtimeClient client) : super(client.currentConnection) {
    _sub = client.connection.listen(emit);
  }

  late final StreamSubscription<RealtimeConnection> _sub;

  @override
  Future<void> close() async {
    unawaited(_sub.cancel());
    return super.close();
  }
}
