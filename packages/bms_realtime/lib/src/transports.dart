import 'dart:async';
import 'dart:convert';

import 'package:bms_models/bms_models.dart';

import 'realtime_client.dart';
import 'realtime_event.dart';
import 'reconnect_policy.dart';

/// Raw message from any pub/sub transport.
class TransportMessage {
  const TransportMessage(this.topic, this.payload);
  final String topic;
  final String payload;
}

/// Minimal pub/sub transport. Implement with `mqtt_client` (MQTT) or
/// `web_socket_channel` + STOMP (backend gateway) when the infrastructure is
/// available; nothing above this interface needs to change.
abstract interface class PubSubTransport {
  Future<void> connect();
  Future<void> disconnect();
  Future<void> subscribe(String topicFilter);
  Stream<TransportMessage> get messages;

  /// Emits when the underlying connection drops unexpectedly.
  Stream<Object> get dropped;
}

/// MQTT topic layout used by station controllers (proposed, see docs):
/// `bms/{stationId}/{cabinetId}/{bay}/telemetry`, `bms/{stationId}/heartbeat`,
/// `bms/{stationId}/cmd/{commandId}/ack`.
abstract final class MqttTopics {
  static String stationTelemetry(String stationId) => 'bms/$stationId/+/+/telemetry';
  static String heartbeat(String stationId) => 'bms/$stationId/heartbeat';
}

/// [RealtimeClient] over a [PubSubTransport] with automatic reconnection.
/// Payloads are JSON matching [PackTelemetry] / [DeviceHeartbeat].
class TransportRealtimeClient implements RealtimeClient {
  TransportRealtimeClient(this._transport, {this.policy = const ReconnectPolicy(), this.topicMapper = _defaultMapper});

  final PubSubTransport _transport;
  final ReconnectPolicy policy;

  /// Maps app-level topics to transport topic filters.
  final String Function(RealtimeTopic) topicMapper;

  static String _defaultMapper(RealtimeTopic t) => t.value;

  final _conn = StreamController<RealtimeConnection>.broadcast();
  final _events = StreamController<(String, RealtimeEvent)>.broadcast();
  final _topics = <String>{};
  RealtimeConnection _current = RealtimeConnection.disconnected;
  StreamSubscription<TransportMessage>? _msgSub;
  StreamSubscription<Object>? _dropSub;
  int _attempt = 0;
  bool _wantConnected = false;
  Timer? _retry;

  @override
  Stream<RealtimeConnection> get connection => _conn.stream;
  @override
  RealtimeConnection get currentConnection => _current;

  void _set(RealtimeConnection c) {
    _current = c;
    _conn.add(c);
  }

  @override
  Future<void> connect() async {
    _wantConnected = true;
    _set(_attempt == 0 ? RealtimeConnection.connecting : RealtimeConnection.reconnecting);
    try {
      await _transport.connect();
      _msgSub ??= _transport.messages.listen(_onMessage);
      _dropSub ??= _transport.dropped.listen((_) => _scheduleReconnect());
      for (final t in _topics) {
        await _transport.subscribe(t);
      }
      _attempt = 0;
      _set(RealtimeConnection.connected);
    } on Object {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (!_wantConnected) return;
    _set(RealtimeConnection.reconnecting);
    _retry?.cancel();
    _retry = Timer(policy.delayFor(_attempt++), connect);
  }

  void _onMessage(TransportMessage m) {
    final event = decode(m);
    if (event != null) _events.add((m.topic, event));
  }

  /// Decodes a transport payload into a [RealtimeEvent].
  static RealtimeEvent? decode(TransportMessage m) {
    try {
      final json = jsonDecode(m.payload) as Map<String, dynamic>;
      if (m.topic.endsWith('/telemetry')) return TelemetryEvent(PackTelemetry.fromJson(json));
      if (m.topic.endsWith('/heartbeat')) return HeartbeatEvent(DeviceHeartbeat.fromJson(json));
      if (m.topic.endsWith('/ack')) {
        return CommandAckEvent(
          json['commandId'] as String,
          success: json['success'] == true,
          error: json['error'] as String?,
        );
      }
      if (json['entity'] is String && json['id'] is String) {
        return EntityChangedEvent(json['entity'] as String, json['id'] as String);
      }
    } on Object {
      return null;
    }
    return null;
  }

  @override
  Stream<RealtimeEvent> subscribe(RealtimeTopic topic) {
    final filter = topicMapper(topic);
    if (_topics.add(filter) && _current == RealtimeConnection.connected) {
      unawaited(_transport.subscribe(filter));
    }
    return _events.stream.where((e) => _matches(filter, e.$1)).map((e) => e.$2);
  }

  /// MQTT-style wildcard match (`+` single level, `#` rest).
  static bool _matches(String filter, String topic) {
    final f = filter.split('/');
    final t = topic.split('/');
    for (var i = 0; i < f.length; i++) {
      if (f[i] == '#') return true;
      if (i >= t.length) return false;
      if (f[i] != '+' && f[i] != t[i]) return false;
    }
    return f.length == t.length;
  }

  @override
  Future<void> disconnect() async {
    _wantConnected = false;
    _retry?.cancel();
    await _transport.disconnect();
    _set(RealtimeConnection.disconnected);
  }

  Future<void> dispose() async {
    await disconnect();
    await _msgSub?.cancel();
    await _dropSub?.cancel();
    await _conn.close();
    await _events.close();
  }
}

/// Direct-to-broker client. Prefer the backend-mediated WebSocket gateway;
/// use this only where direct device access is explicitly required.
class MqttRealtimeClient extends TransportRealtimeClient {
  MqttRealtimeClient(super.transport, {super.policy})
    : super(
        topicMapper: (t) {
          final v = t.value;
          if (v.startsWith('stations/') && v.endsWith('/telemetry')) {
            return MqttTopics.stationTelemetry(v.split('/')[1]);
          }
          if (v.startsWith('stations/') && v.endsWith('/heartbeat')) return MqttTopics.heartbeat(v.split('/')[1]);
          return 'bms/$v';
        },
      );
}
