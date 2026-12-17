import 'dart:async';
import 'dart:math' as math;

import 'package:bms_models/bms_models.dart';

import 'realtime_client.dart';
import 'realtime_event.dart';

/// A pack the simulator should animate.
class SimulatedPack {
  SimulatedPack({
    required this.packId,
    required this.stationId,
    required this.cabinetId,
    required this.bayNumber,
    required this.soc,
    required this.tempC,
    this.charging = true,
    this.soh = 95,
    this.faultCode,
  });

  final String packId;
  final String stationId;
  final String cabinetId;
  final int bayNumber;
  double soc;
  double tempC;
  bool charging;
  int soh;
  String? faultCode;
}

/// Generates realistic telemetry (SoC climbing while charging, temperature
/// drift, voltage tracking SoC) and heartbeats, and can simulate drops.
/// Used while device infrastructure and the backend are unavailable.
class SimulatedRealtimeClient implements RealtimeClient {
  SimulatedRealtimeClient({
    List<SimulatedPack> packs = const [],
    this.tick = const Duration(seconds: 2),
    math.Random? random,
    this.offlineStations = const {},
  }) : _packs = {for (final p in packs) p.packId: p},
       _random = random ?? math.Random(42);

  final Map<String, SimulatedPack> _packs;
  final Duration tick;
  final math.Random _random;
  final Set<String> offlineStations;

  final _conn = StreamController<RealtimeConnection>.broadcast();
  final _events = StreamController<(String, RealtimeEvent)>.broadcast();
  RealtimeConnection _current = RealtimeConnection.disconnected;
  Timer? _timer;
  bool _disposed = false;

  @override
  Stream<RealtimeConnection> get connection => _conn.stream;
  @override
  RealtimeConnection get currentConnection => _current;

  void _set(RealtimeConnection c) {
    _current = c;
    if (!_conn.isClosed) _conn.add(c);
  }

  void addPack(SimulatedPack p) => _packs[p.packId] = p;
  void removePack(String packId) => _packs.remove(packId);
  SimulatedPack? pack(String packId) => _packs[packId];

  @override
  Future<void> connect() async {
    _set(RealtimeConnection.connecting);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_disposed) return;
    _set(RealtimeConnection.connected);
    _timer?.cancel();
    _timer = Timer.periodic(tick, (_) => _emitTick());
    _emitTick();
  }

  /// Simulates a network drop followed by automatic recovery.
  Future<void> simulateDrop({Duration downFor = const Duration(seconds: 4)}) async {
    _timer?.cancel();
    _set(RealtimeConnection.reconnecting);
    await Future<void>.delayed(downFor);
    if (!_disposed) await connect();
  }

  /// Publishes a domain change notification (used by the mock backend).
  void publishEntityChange(String userTopic, String entity, String id) {
    if (!_events.isClosed) _events.add((userTopic, EntityChangedEvent(entity, id)));
  }

  void publishCommandAck(String commandId, {required bool success, String? error}) {
    if (!_events.isClosed)
      _events.add(('commands/$commandId', CommandAckEvent(commandId, success: success, error: error)));
  }

  void _emitTick() {
    if (_events.isClosed) return;
    final now = DateTime.now();
    final stations = <String>{};
    for (final p in _packs.values) {
      stations.add(p.stationId);
      if (offlineStations.contains(p.stationId)) continue;
      if (p.faultCode == null) {
        if (p.charging) p.soc = math.min(100, p.soc + 0.15 + _random.nextDouble() * 0.2);
        if (p.soc >= 100) p.charging = false;
        p.tempC += (_random.nextDouble() - 0.5) * 0.4 + (p.charging ? 0.02 : -0.03);
        p.tempC = p.tempC.clamp(24, 44);
      } else {
        p.tempC = (p.tempC + (_random.nextDouble() - 0.4) * 0.3).clamp(55, 66);
      }
      final t = PackTelemetry(
        packId: p.packId,
        at: now,
        soc: p.soc.round(),
        voltage: double.parse((44 + p.soc * 0.088).toStringAsFixed(1)),
        currentA: p.charging ? double.parse((8 + _random.nextDouble() * 2).toStringAsFixed(1)) : 0,
        tempC: double.parse(p.tempC.toStringAsFixed(1)),
        soh: p.soh,
        charging: p.charging,
        stationId: p.stationId,
        cabinetId: p.cabinetId,
        bayNumber: p.bayNumber,
        faultCode: p.faultCode,
      );
      _events
        ..add(('stations/${p.stationId}/telemetry', TelemetryEvent(t)))
        ..add(('packs/${p.packId}/telemetry', TelemetryEvent(t)));
    }
    for (final s in stations) {
      _events.add((
        'stations/$s/heartbeat',
        HeartbeatEvent(
          DeviceHeartbeat(
            stationId: s,
            at: now,
            state: offlineStations.contains(s) ? DeviceLinkState.offline : DeviceLinkState.online,
          ),
        ),
      ));
    }
  }

  @override
  Stream<RealtimeEvent> subscribe(RealtimeTopic topic) =>
      _events.stream.where((e) => e.$1 == topic.value).map((e) => e.$2);

  @override
  Future<void> disconnect() async {
    _timer?.cancel();
    _set(RealtimeConnection.disconnected);
  }

  Future<void> dispose() async {
    _disposed = true;
    _timer?.cancel();
    await _conn.close();
    await _events.close();
  }
}
