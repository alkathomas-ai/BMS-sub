import 'package:bms_core/bms_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('guard turns AppExceptions into typed failures', () async {
      final r = await Result.guard<int>(() async => throw const NotFoundException('gone'));
      expect(r.failureOrNull, isA<NotFoundFailure>());
      expect(r.failureOrNull!.message, 'gone');
    });

    test('map and fold', () {
      const Result<int> ok = Result.ok(2);
      expect(ok.map((v) => v * 3).valueOrNull, 6);
      expect(ok.fold((f) => -1, (v) => v), 2);
      const Result<int> err = Result.err(NetworkFailure());
      expect(err.map((v) => v * 3).failureOrNull, isA<NetworkFailure>());
    });
  });

  group('BmsFormat', () {
    test('inr uses lakh grouping', () {
      expect(BmsFormat.inr(455), '₹455');
      expect(BmsFormat.inr(125000), '₹1,25,000');
    });

    test('relative time', () {
      final now = DateTime(2026, 12, 7, 9, 41);
      expect(BmsFormat.ago(now.subtract(const Duration(minutes: 4)), now), '4 min ago');
    });

    test('units', () {
      expect(BmsFormat.km(1.2), '1.2 km');
      expect(BmsFormat.km(14), '14 km');
      expect(BmsFormat.hm(DateTime(2026, 1, 1, 9, 5)), '09:05');
      expect(BmsFormat.percent(97.6), '98%');
    });
  });

  test('environment falls back to mocks without an API URL', () {
    final env = AppEnvironment.fromDefines();
    expect(env.useMocks, isTrue);
    expect(env.stage, BmsStage.dev);
  });

  test('in-memory stores round-trip', () async {
    final kv = InMemoryKeyValueStore();
    await kv.setString('k', 'v');
    expect(kv.getString('k'), 'v');
    final s = InMemorySecureStore();
    await s.write('t', 'secret');
    expect(await s.read('t'), 'secret');
    await s.delete('t');
    expect(await s.read('t'), isNull);
  });
}
