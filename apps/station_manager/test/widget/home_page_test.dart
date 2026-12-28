import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/app/routes.dart';
import 'package:station_manager/features/alerts/presentation/pages/alerts_page.dart';
import 'package:station_manager/features/home/presentation/pages/home_page.dart';
import 'package:station_manager/features/home/presentation/widgets/fleet_cards.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(setUpDi);
  tearDown(tearDownDi);

  testWidgets('Home shows the greeting, role card and sections', (tester) async {
    await signInSneha();
    await pumpApp(tester, initialLocation: Routes.home);

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.textContaining(', Sneha'), findsOneWidget);
    expect(find.text('Station manager'), findsOneWidget);
    expect(find.textContaining('stations running'), findsOneWidget);
    expect(find.text('Swaps today'), findsOneWidget);
    expect(find.text('Work orders'), findsOneWidget);
    expect(find.text('Report fault'), findsOneWidget);
    expect(find.text('Request packs'), findsOneWidget);
    // Door rule: the SM never opens a cabinet / door from Home.
    expect(find.textContaining('open the cabinet'), findsNothing);
    expect(find.text('Open door'), findsNothing);
  });

  testWidgets('Batteries card opens the Batteries sheet', (tester) async {
    await signInSneha();
    await pumpApp(tester, initialLocation: Routes.home);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Batteries: \d+ packs')));
    await settle(tester);

    expect(find.byType(BatteriesSheet), findsOneWidget);
    expect(find.text('By station'), findsOneWidget);
    expect(find.textContaining('% of packs'), findsNWidgets(3));
    expect(find.text('Offline · last known'), findsOneWidget);
    expect(find.text('View stations'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);
    expect(find.byType(BatteriesSheet), findsNothing);
  });

  testWidgets('Work orders "View all" opens Alerts', (tester) async {
    await signInSneha();
    await pumpApp(tester, initialLocation: Routes.home);

    final viewAll = find.bySemanticsLabel('View all');
    await tester.scrollUntilVisible(viewAll, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(viewAll);
    await settle(tester);

    expect(find.byType(AlertsPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });
}
