import 'package:bms_models/bms_models.dart';
import 'package:equatable/equatable.dart';

/// Connection state of the realtime link ("Live · connected" / "Reconnecting…").
enum RealtimeConnection { connecting, connected, reconnecting, disconnected }

/// Everything the apps can receive in real time. Screens subscribe to these
/// through repositories/blocs — never to a transport directly.
sealed class RealtimeEvent extends Equatable {
  const RealtimeEvent();
}

final class TelemetryEvent extends RealtimeEvent {
  const TelemetryEvent(this.telemetry);
  final PackTelemetry telemetry;
  @override
  List<Object?> get props => [telemetry];
}

final class HeartbeatEvent extends RealtimeEvent {
  const HeartbeatEvent(this.heartbeat);
  final DeviceHeartbeat heartbeat;
  @override
  List<Object?> get props => [heartbeat];
}

/// Backend says an entity changed (e.g. work order WO-1042) — refetch it.
final class EntityChangedEvent extends RealtimeEvent {
  const EntityChangedEvent(this.entity, this.id);
  final String entity;
  final String id;
  @override
  List<Object?> get props => [entity, id];
}

final class CommandAckEvent extends RealtimeEvent {
  const CommandAckEvent(this.commandId, {required this.success, this.error});
  final String commandId;
  final bool success;
  final String? error;
  @override
  List<Object?> get props => [commandId, success, error];
}

/// Topic filter used when subscribing.
class RealtimeTopic extends Equatable {
  const RealtimeTopic._(this.value);

  /// All telemetry for a station: `stations/{id}/telemetry`.
  factory RealtimeTopic.stationTelemetry(String stationId) => RealtimeTopic._('stations/$stationId/telemetry');

  /// One pack: `packs/{id}/telemetry`.
  factory RealtimeTopic.pack(String packId) => RealtimeTopic._('packs/$packId/telemetry');

  /// Station heartbeat: `stations/{id}/heartbeat`.
  factory RealtimeTopic.heartbeat(String stationId) => RealtimeTopic._('stations/$stationId/heartbeat');

  /// Domain changes for the signed-in user: `users/{id}/events`.
  factory RealtimeTopic.userEvents(String userId) => RealtimeTopic._('users/$userId/events');

  final String value;
  @override
  List<Object?> get props => [value];
}
