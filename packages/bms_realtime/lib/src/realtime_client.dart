import 'realtime_event.dart';

/// Transport-agnostic realtime API used by repositories.
///
/// Recommended production setup (see docs/architecture.md): devices publish
/// over MQTT to the broker, the Java backend consumes, authorises and fans out
/// to apps over WebSocket/STOMP. Apps therefore normally use the
/// WebSocket-backed client; [MqttRealtimeClient] exists for cases where direct
/// broker access is explicitly required (e.g. a field diagnostics tool).
abstract interface class RealtimeClient {
  Stream<RealtimeConnection> get connection;
  RealtimeConnection get currentConnection;

  Future<void> connect();
  Future<void> disconnect();

  /// Hot stream of events for [topic]. Subscriptions survive reconnects.
  Stream<RealtimeEvent> subscribe(RealtimeTopic topic);
}
