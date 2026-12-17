import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:bms_realtime/bms_realtime.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTransport implements PubSubTransport {
  final _msgs = StreamController<TransportMessage>.broadcast();
  final _drops = StreamController<Object>.broadcast();
  final subscribed = <String>[];
  int connects = 0;
  bool failNext = false;

  @override
  Future<void> connect() async {
    connects++;
    if (failNext) {
      failNext = false;
      throw Exception('refused');
    }
  }

  @override
  Future<void> disconnect() async {}
  @override
  Future<void> subscribe(String topicFilter) async => subscribed.add(topicFilter);
  @override
  Stream<TransportMessage> get messages => _msgs.stream;
  @override
  Stream<Object> get dropped => _drops.stream;

  void push(String topic, Map<String, Object?> json) => _msgs.add(TransportMessage(topic, jsonEncode(json)));
  void drop() => _drops.add('lost');
}

void main() {
  test('backoff grows exponentially and is capped', () {
    const p = ReconnectPolicy(jitter: 0, max: Duration(seconds: 8));
    expect(p.delayFor(0), const Duration(seconds: 1));
    expect(p.delayFor(2), const Duration(seconds: 4));
    expect(p.delayFor(10), const Duration(seconds: 8));
    final jittered = const ReconnectPolicy().delayFor(1, math.Random(1));
    expect(jittered.inMilliseconds, inInclusiveRange(1600, 2400));
  });

  test('MQTT client maps topics, decodes telemetry and wildcard-matches', () async {
    final t = FakeTransport();
    final client = MqttRealtimeClient(t, policy: const ReconnectPolicy(initial: Duration(milliseconds: 1), jitter: 0));
    final events = client.subscribe(RealtimeTopic.stationTelemetry('station1'));
    await client.connect();
    expect(t.subscribed, contains('bms/station1/+/+/telemetry'));
    final next = events.first;
    t.push('bms/station1/C1/4/telemetry', {
      'packId': 'PK-127',
      'at': DateTime(2026, 11, 30, 9, 11).toIso8601String(),
      'soc': 72,
      'voltage': 51.8,
      'currentA': 0.0,
      'tempC': 61.0,
      'soh': 89,
      'faultCode': 'BMS_E12',
    });
    final e = await next as TelemetryEvent;
    expect(e.telemetry.packId, 'PK-127');
    expect(e.telemetry.faultCode, 'BMS_E12');
    await client.dispose();
  });

  test('reconnects after a drop', () async {
    final t = FakeTransport();
    final client = TransportRealtimeClient(
      t,
      policy: const ReconnectPolicy(initial: Duration(milliseconds: 5), jitter: 0),
    );
    final states = <RealtimeConnection>[];
    client.connection.listen(states.add);
    await client.connect();
    t.drop();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      states,
      containsAllInOrder([RealtimeConnection.connected, RealtimeConnection.reconnecting, RealtimeConnection.connected]),
    );
    expect(t.connects, 2);
    await client.dispose();
  });

  test('simulator emits rising SoC while charging', () async {
    final sim = SimulatedRealtimeClient(
      tick: const Duration(milliseconds: 10),
      packs: [SimulatedPack(packId: 'PK-1', stationId: 's', cabinetId: 'C1', bayNumber: 1, soc: 50, tempC: 30)],
    );
    final frames = sim.subscribe(RealtimeTopic.pack('PK-1')).cast<TelemetryEvent>().take(5).toList();
    await sim.connect();
    final list = await frames;
    expect(list.last.telemetry.soc, greaterThanOrEqualTo(list.first.telemetry.soc));
    await sim.dispose();
  });
}
