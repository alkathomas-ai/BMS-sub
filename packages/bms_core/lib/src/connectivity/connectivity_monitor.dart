import 'dart:async';

enum NetworkStatus { online, offline }

/// Abstraction for offline-aware UI. A platform implementation
/// (e.g. connectivity_plus) can be plugged in later without touching features.
abstract interface class ConnectivityMonitor {
  NetworkStatus get current;
  Stream<NetworkStatus> get changes;
}

/// Manually controlled monitor — default in dev/mock builds and tests.
class ManualConnectivityMonitor implements ConnectivityMonitor {
  ManualConnectivityMonitor([this._status = NetworkStatus.online]);
  NetworkStatus _status;
  final _controller = StreamController<NetworkStatus>.broadcast();

  @override
  NetworkStatus get current => _status;
  @override
  Stream<NetworkStatus> get changes => _controller.stream;

  void set(NetworkStatus status) {
    _status = status;
    _controller.add(status);
  }

  Future<void> dispose() => _controller.close();
}
