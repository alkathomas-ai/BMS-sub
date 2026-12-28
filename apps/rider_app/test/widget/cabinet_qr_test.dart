import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';
import 'package:rider_app/features/swap/domain/cabinet_qr.dart';
import 'package:rider_app/features/swap/domain/swap_models.dart';
import 'package:rider_app/features/swap/domain/swap_repository.dart';
import 'package:rider_app/features/swap/presentation/widgets/cabinet_scanner.dart';

import '../helpers/harness.dart';

/// Real QR scanning on 07a2: the cabinet code format, the backend check and the
/// scan page reacting to a code the camera read.
void main() {
  group('CabinetQr', () {
    test('parses snapgo://cabinet/<station>/<cabinet>', () {
      expect(CabinetQr.parse('snapgo://cabinet/kaloor-hub/C1'), const CabinetQr('kaloor-hub', 'C1'));
      expect(CabinetQr.parse('  SNAPGO://Cabinet/kaloor-hub/c2/ '), const CabinetQr('kaloor-hub', 'C2'));
      expect(const CabinetQr('mg-road', 'C1').encode(), 'snapgo://cabinet/mg-road/C1');
    });

    test('carries location and a token', () {
      const qr = CabinetQr('kaloor-hub', 'C1', lat: 9.9975, lng: 76.3005, token: 'a1b2c3');
      expect(qr.encode(), 'snapgo://cabinet/kaloor-hub/C1?lat=9.9975&lng=76.3005&token=a1b2c3');
      expect(CabinetQr.parse(qr.encode()), qr);
      final p = CabinetQr.parse('snapgo://cabinet/kaloor-hub/c1?lat=9.9975&lng=76.3005&token=a1b2c3')!;
      expect(p.hasLocation, isTrue);
      expect(p.token, 'a1b2c3');
    });

    test('ignores a bad location, keeps the rest', () {
      final p = CabinetQr.parse('snapgo://cabinet/kaloor-hub/C1?lat=abc&lng=76&token=t')!;
      expect(p.hasLocation, isFalse);
      expect(p.token, 't');
      expect(CabinetQr.parse('snapgo://cabinet/kaloor-hub/C1?lat=95&lng=76')!.hasLocation, isFalse);
    });

    test('rejects anything else', () {
      for (final raw in [
        '',
        'hello',
        'https://snapgo.in/cabinet/kaloor-hub/C1',
        'snapgo://charger/kaloor-hub/C1',
        'snapgo://cabinet/kaloor-hub',
        'snapgo://cabinet/kaloor-hub/C1/extra',
      ]) {
        expect(CabinetQr.parse(raw), isNull, reason: raw);
      }
    });
  });

  group('MockSwapRepository.unlock with a scanned code', () {
    late GetIt g;
    late SwapRepository repo;
    late String id;
    setUp(() async {
      g = await makeDi();
      repo = g<SwapRepository>();
      id = (await repo.start(stationId: 'kaloor-hub')).valueOrNull!.id;
    });
    tearDown(() => g.reset());

    Future<String?> unlock(String code) async =>
        (await repo.unlock(id, UnlockMethod.qr, code: code)).failureOrNull?.message;

    test('a cabinet at this station unlocks', () async {
      expect(await unlock('snapgo://cabinet/kaloor-hub/C2'), isNull);
    });

    test('another station, an unknown cabinet or junk is refused', () async {
      expect(await unlock('snapgo://cabinet/vyttila-hub/C1'), contains('Vyttila'));
      expect(await unlock('snapgo://cabinet/kaloor-hub/C9'), 'Cabinet C9 isn’t at Kaloor Hub.');
      expect(await unlock('https://example.com'), contains('isn’t a SnapGo cabinet code'));
    });
  });

  group('scan page', () {
    late GetIt g;
    tearDown(() => g.reset());

    Future<void> openScan(WidgetTester tester) async {
      await pumpRiderApp(tester, g, initialLocation: Routes.swapStart('kaloor-hub', from: Routes.home));
      await tapVisible(tester, find.text('Scan QR').last);
      expect(currentPath(tester), Routes.swapScan);
    }

    void scanned(WidgetTester tester, String raw) =>
        tester.widget<CabinetScanner>(find.byType(CabinetScanner)).onCode(CabinetQr.parse(raw)!, raw);

    testWidgets('a code from this station unlocks and runs the checks', (tester) async {
      g = await tester.runAsync(makeDi) as GetIt;
      await openScan(tester);
      scanned(tester, 'snapgo://cabinet/kaloor-hub/C1');
      await settle(tester);
      expect(currentPath(tester), Routes.swapVerified);
    });

    testWidgets('a code from another station stays on the scan page with a message', (tester) async {
      g = await tester.runAsync(makeDi) as GetIt;
      await openScan(tester);
      scanned(tester, 'snapgo://cabinet/mg-road/C1');
      await settle(tester);
      expect(currentPath(tester), Routes.swapScan);
      expect(find.textContaining('That cabinet is at M.G. Road'), findsOneWidget);
    });
  });
}
