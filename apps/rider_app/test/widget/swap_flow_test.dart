import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';
import 'package:rider_app/features/wallet/domain/wallet_repository.dart';

import '../helpers/harness.dart';

/// End-to-end swap flow on the mock backend: 07a → 07i.
void main() {
  late GetIt g;
  tearDown(() => g.reset());

  Future<void> startAndScan(WidgetTester tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.swapStart('kaloor-hub', from: Routes.home));
    expect(find.text('Swap your battery'), findsOneWidget);
    expect(find.byType(BmsNavBar), findsNothing);
    await tapVisible(tester, find.text('Scan QR').last);
    expect(currentPath(tester), Routes.swapScan);
    expect(find.text('Unlock the cabinet'), findsOneWidget);
    await tapVisible(tester, find.text('Scan QR').last);
  }

  testWidgets('happy path ends on the receipt and Done goes Home', (tester) async {
    g = await tester.runAsync(makeDi) as GetIt;
    await startAndScan(tester);

    expect(currentPath(tester), Routes.swapVerified);
    expect(find.text('You’re all set'), findsOneWidget);
    await tapVisible(tester, find.text('Open the cabinet'));

    expect(currentPath(tester), Routes.swapReturn);
    expect(find.text('Return your pack'), findsOneWidget);
    await tapVisible(tester, find.text('I’ve returned my pack'));

    expect(currentPath(tester), Routes.swapPickup);
    expect(find.text('Take your new pack'), findsOneWidget);
    await tapVisible(tester, find.text('I’ve taken the new pack'));

    expect(currentPath(tester), Routes.swapFit);
    await tapVisible(tester, find.text('Pack fitted, finish'));

    expect(currentPath(tester), Routes.swapReceipt);
    expect(find.text('Swap complete'), findsWidgets);
    expect(find.byType(BmsNavBar), findsNothing);

    await tapVisible(tester, find.text('Done'));
    expect(currentPath(tester), Routes.home);
    expect(find.byType(BmsNavBar), findsOneWidget);
  });

  testWidgets('unpaid dues lock the cabinet; paying from the wallet unlocks it', (tester) async {
    g = await tester.runAsync(() => makeDi(duesInr: 455)) as GetIt;
    await startAndScan(tester);

    expect(currentPath(tester), Routes.swapLocked);
    expect(find.text('Cabinet stays locked'), findsOneWidget);
    expect(find.textContaining('₹455'), findsWidgets);

    await tapVisible(tester, find.text('Pay ₹455'));
    expect(find.text('Pay ₹455 from your wallet?'), findsOneWidget);
    await tester.tap(find.text('Pay ₹455').last);
    await settle(tester);

    expect(currentPath(tester), Routes.swapVerified);
    expect(find.text('You’re all set'), findsOneWidget);
    final wallet = (await tester.runAsync(() => g<WalletRepository>().wallet()))!.valueOrNull!;
    expect(wallet.duesInr, 0);
    expect(wallet.balanceInr, 1240 - 455);
  });
}
