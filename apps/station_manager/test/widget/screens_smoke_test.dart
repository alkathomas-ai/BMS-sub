import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/app/routes.dart';

import '../helpers/test_app.dart';

/// Renders every screen with live mock data: no layout errors, key copy present.
void main() {
  setUp(setUpDi);
  tearDown(tearDownDi);

  Future<void> open(WidgetTester tester, String location) async {
    await signInSneha();
    await pumpApp(tester, initialLocation: location);
  }

  testWidgets('Stations', (tester) async {
    await open(tester, Routes.stations);
    expect(find.text('Request packs'), findsOneWidget);
  });

  testWidgets('Station detail views', (tester) async {
    await open(tester, Routes.station('porter1'));
    for (final view in ['Chargers', 'Bookings', 'Activity', 'Bays']) {
      await tester.tap(find.text(view).first);
      await settle(tester);
    }
    expect(find.text('Porter1'), findsWidgets);
  });

  testWidgets('Offline station', (tester) async {
    await open(tester, Routes.station('porter5'));
    expect(find.textContaining('offline'), findsWidgets);
  });

  testWidgets('Swaps today', (tester) async {
    await open(tester, Routes.swaps('porter1'));
    expect(find.text('Swaps today'), findsOneWidget);
    await tester.tap(find.text('Completed').first);
    await settle(tester);
  });

  testWidgets('Bay control (faulted, not reported)', (tester) async {
    await open(tester, Routes.bay('porter1', 'C1', 4));
    expect(find.text('Report this fault'), findsOneWidget);
  });

  testWidgets('Bay control (escalated work order)', (tester) async {
    await open(tester, Routes.bay('porter1', 'C2', 6));
    expect(find.textContaining('WO-1039'), findsWidgets);
  });

  testWidgets('Alerts and work orders', (tester) async {
    await open(tester, Routes.alerts);
    expect(find.text('Cell over-temperature'), findsWidgets);
    // A rider's report from the Rider app shows where it happened and who sent it.
    await tester.scrollUntilVisible(find.text('Door did not open'), 200);
    expect(find.text('Rider report'), findsOneWidget);
    expect(find.text('Porter1 · C1 · Bay 2'), findsOneWidget);
    expect(find.text('Pack PK-2041'), findsOneWidget);
    expect(find.textContaining('Arjun Menon'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Work orders'), -200);
    await tester.tap(find.text('Work orders'));
    await settle(tester);
    expect(find.text('Read only · your Service Manager runs these'), findsOneWidget);
  });

  testWidgets('Inventory with request sheet', (tester) async {
    await open(tester, Routes.inventory);
    expect(find.text('MY REQUESTS'), findsOneWidget);
    await tester.tap(find.text('Request packs').first);
    await settle(tester);
    expect(find.text('Send to Inventory Manager'), findsOneWidget);
  });

  testWidgets('Account', (tester) async {
    await open(tester, Routes.account);
    expect(find.text('Your Service Manager'), findsOneWidget);
    expect(find.text('Bay and charger faults'), findsOneWidget);
  });

  testWidgets('Notifications', (tester) async {
    await open(tester, Routes.notifications);
    expect(find.text('Notifications'), findsWidgets);
  });

  testWidgets('Report a fault', (tester) async {
    await open(tester, Routes.reportFault());
    expect(find.text('Add a note or a photo'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('report-notes')), 'Bay is hot to touch');
    await settle(tester);
    expect(find.text('Submit and lock bay'), findsOneWidget);

    // A2 through the UI: submit, then track the new issue.
    await tester.tap(find.text('Submit and lock bay'));
    await settle(tester);
    expect(find.text('Track this issue'), findsOneWidget);
    await tester.tap(find.text('Track this issue'));
    await settle(tester);
    expect(find.textContaining('Issue · Porter1'), findsWidgets);
  });

  testWidgets('Report a fault: "Other" asks for a title', (tester) async {
    await open(tester, Routes.reportFault());
    final title = find.byKey(const Key('report-other-title'));
    expect(title, findsNothing);
    await tester.ensureVisible(find.bySemanticsLabel('Other'));
    await tester.tap(find.bySemanticsLabel('Other'));
    await settle(tester);
    expect(title, findsOneWidget);
    await tester.enterText(find.byKey(const Key('report-notes')), 'Rattling from the top');
    await settle(tester);
    expect(find.text('Add a title for the fault'), findsOneWidget);
    await tester.enterText(title, 'Cabinet fan noisy');
    await settle(tester);
    expect(find.text('Submit and lock bay'), findsOneWidget);
    await tester.tap(find.text('Submit and lock bay'));
    await settle(tester);
    expect(find.text('Track this issue'), findsOneWidget);
  });

  testWidgets('Work order detail', (tester) async {
    await open(tester, Routes.workOrder('WO-1039'));
    expect(find.textContaining('WO-1039'), findsWidgets);
  });

  testWidgets('Work order messages', (tester) async {
    await open(tester, Routes.workOrderMessages('WO-1039'));
    expect(find.byKey(const Key('thread-input')), findsOneWidget);
  });
}
