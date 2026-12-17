import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';
import 'package:rider_app/core/mock/rider_mock_store.dart';
import 'package:rider_app/features/charging/data/mock_charging_repository.dart';
import 'package:rider_app/features/charging/domain/charging_repository.dart';

import '../helpers/harness.dart';

/// End-to-end charge flow on the mock backend: 13a → 13i.
void main() {
  late GetIt g;
  tearDown(() => g.reset());

  testWidgets('at the station: unlock, plug in, charge, stop, pay, receipt', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    await pumpRiderApp(
      tester,
      g,
      initialLocation: Routes.chargeStart(stationId: 'kaloor-hub', from: Routes.home),
    );

    expect(find.text('Charge here now'), findsOneWidget);
    expect(find.text('You’re at Kaloor Hub'), findsOneWidget);
    expect(find.byType(BmsNavBar), findsNothing);
    await tapVisible(tester, find.text('Charge now on Charger 2'));

    expect(currentPath(tester), Routes.chargeScan);
    expect(find.text('Unlock the charger'), findsOneWidget);
    await tapVisible(tester, find.text('Scan QR'));
    expect(find.text('Charger 2 unlocked'), findsOneWidget);
    await tapVisible(tester, find.text('Plug in my scooter'));

    expect(currentPath(tester), Routes.chargePlug);
    expect(find.text('Plug the cable into your scooter'), findsOneWidget);
    await tapVisible(tester, find.text('I’ve plugged in'));
    expect(find.text('Connected · ready to charge'), findsOneWidget);
    await tapVisible(tester, find.text('Start charging'));

    expect(currentPath(tester), Routes.chargeSession);
    expect(find.text('You’re free to go'), findsOneWidget);
    final repo = g<ChargingRepository>() as MockChargingRepository;
    repo.advance(g<RiderMockStore>().charging.keys.single, minutes: 30);
    await settle(tester);
    expect(find.text('Stop charging · ₹75 so far'), findsOneWidget);
    await tapVisible(tester, find.text('Stop charging · ₹75 so far'));

    expect(currentPath(tester), Routes.chargeUnplug);
    expect(find.text('Charging stopped'), findsOneWidget);
    await tapVisible(tester, find.text('I’ve unplugged · Pay ₹75'));

    expect(currentPath(tester), Routes.chargePay);
    expect(find.text('Amount to pay'), findsOneWidget);
    await tapVisible(tester, find.text('Pay ₹75 from wallet'));

    expect(currentPath(tester), Routes.chargeReceipt);
    expect(find.text('Paid · ride on'), findsOneWidget);
    expect(g<RiderMockStore>().balanceInr, 1240 - 75);
    await tapVisible(tester, find.text('Done'));
    expect(currentPath(tester), Routes.home);
  });

  testWidgets('dues block unlocking until they are paid from the wallet', (tester) async {
    g = await tester.runAsync(() => makeDi(duesInr: 120)) as GetIt;
    await pumpRiderApp(
      tester,
      g,
      initialLocation: Routes.chargeStart(stationId: 'kaloor-hub', from: Routes.home),
    );
    await tapVisible(tester, find.text('Charge now on Charger 2'));

    expect(currentPath(tester), Routes.chargeScan);
    expect(find.text('Clear your dues to charge'), findsNothing);
    await tapVisible(tester, find.text('Scan QR'));
    expect(g<RiderMockStore>().charging, isEmpty);
    expect(find.text('Clear your dues to charge'), findsOneWidget);
    await tapVisible(tester, find.text('Pay ₹120 dues from wallet'));
    await tapVisible(tester, find.text('Pay ₹120'));

    expect(g<RiderMockStore>().duesInr, 0);
    expect(find.text('Clear your dues to charge'), findsNothing);
    await tapVisible(tester, find.text('Scan QR'));
    expect(find.text('Charger 2 unlocked'), findsOneWidget);
  });

  testWidgets('finding a charger: filter, navigate, arrive, back retraces', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    await pumpRiderApp(tester, g, initialLocation: Routes.chargeStart(from: Routes.home));

    expect(find.text('Chargers near you'), findsOneWidget);
    await tapVisible(tester, find.text('Fast DC'));
    expect(find.textContaining('Navigate to Kaloor Hub'), findsOneWidget);
    await tapVisible(tester, find.textContaining('Navigate to Kaloor Hub'));

    expect(currentPath(tester), Routes.chargeNav);
    await tapVisible(tester, find.text('I’ve arrived'));

    expect(currentPath(tester), Routes.chargeHow);
    expect(find.text('Charge your scooter'), findsOneWidget);
    expect(find.textContaining('Charger 3 · Fast DC'), findsOneWidget);
    await tapVisible(tester, find.text('Scan charger QR'));
    expect(currentPath(tester), Routes.chargeScan);

    await tapVisible(tester, find.bySemanticsLabel('Back'));
    expect(currentPath(tester), Routes.chargeHow);
    await tapVisible(tester, find.bySemanticsLabel('Back'));
    expect(currentPath(tester), Routes.chargeNav);
    await tapVisible(tester, find.text('Cancel'));
    expect(currentPath(tester), Routes.charge);
    await tapVisible(tester, find.bySemanticsLabel('Back'));
    expect(currentPath(tester), Routes.home);
  });

  testWidgets('an unfinished session resumes on its screen', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    final repo = g<ChargingRepository>();
    final s = (await tester.runAsync(() => repo.unlock('kaloor-hub', 'kh-ch2')))!.valueOrNull!;
    await tester.runAsync(() => repo.plugIn(s.id));
    await tester.runAsync(() => repo.startCharging(s.id));

    await pumpRiderApp(tester, g, initialLocation: Routes.chargeStart(from: Routes.home));
    expect(currentPath(tester), Routes.chargeSession);
    expect(find.text('You’re free to go'), findsOneWidget);
  });
}
