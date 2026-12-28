import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/app/routes.dart';

import '../helpers/test_app.dart';

/// Stations tab, Station detail (+ ⋯ sheet) and Swaps (brief §3.2, §3.3, §3.6).
void main() {
  setUp(setUpDi);
  tearDown(tearDownDi);

  Future<void> open(WidgetTester tester, String location) async {
    await signInSneha();
    await pumpApp(tester, initialLocation: location);
  }

  Finder card(String name) => find.bySemanticsLabel(RegExp('^$name, '));

  testWidgets('Stations: segmented filter and search filter the cards', (tester) async {
    await open(tester, Routes.stations);
    expect(find.text('My stations'), findsOneWidget);
    expect(card('Station1'), findsOneWidget);
    expect(card('Station5'), findsOneWidget);
    expect(find.text('Open door'), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Offline$')).last);
    await settle(tester);
    expect(card('Station5'), findsOneWidget);
    expect(card('Station1'), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Faults$')).last);
    await settle(tester);
    expect(card('Station1'), findsOneWidget);
    expect(card('Station5'), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^All')).last);
    await tester.tap(find.bySemanticsLabel('Search stations'));
    await settle(tester);
    await tester.enterText(
      find.descendant(of: find.byKey(const Key('stations-search')), matching: find.byType(TextField)),
      'station2',
    );
    await settle(tester);
    expect(card('Station2'), findsOneWidget);
    expect(card('Station1'), findsNothing);
  });

  testWidgets('Station detail: bays, jobs and the ⋯ sheet', (tester) async {
    await open(tester, Routes.station('station1'));
    expect(find.textContaining('need'), findsWidgets);
    expect(find.text('Open jobs here'), findsOneWidget);
    expect(find.text('Report fault'), findsOneWidget);
    expect(find.text('Open door'), findsNothing);
    expect(
      find.textContaining('(Engineer)').evaluate().isNotEmpty ||
          find.textContaining('(Service manager)').evaluate().isNotEmpty,
      isTrue,
    );

    await tester.tap(find.bySemanticsLabel('More options'));
    await settle(tester);
    expect(find.text('Station info'), findsOneWidget);
    for (final a in ['Call the site', 'Open in Maps', 'Station history', 'Lock all bays']) {
      expect(find.bySemanticsLabel(RegExp('^$a')), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel(RegExp('^Lock all bays')));
    await settle(tester);
    expect(find.text('Lock all bays?'), findsOneWidget);
  });

  testWidgets('Station detail: Chargers, Bookings and Activity views', (tester) async {
    await open(tester, Routes.station('station1'));
    Finder tab(String l) => find.bySemanticsLabel(RegExp('^$l')).last;

    await tester.tap(tab('Chargers'));
    await settle(tester);
    expect(find.text('Report a charger fault'), findsOneWidget);
    expect(find.text('Open jobs here'), findsNothing);

    await tester.tap(tab('Bookings'));
    await settle(tester);
    expect(find.text('Open jobs here'), findsNothing);

    await tester.tap(tab('Activity'));
    await settle(tester);
    expect(find.text('All'), findsWidgets);
    expect(find.text('Commands'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Commands').last);
    await settle(tester);

    await tester.tap(tab('Bays'));
    await settle(tester);
    expect(find.text('Open jobs here'), findsOneWidget);
  });

  testWidgets('Swaps: segmented filter keeps full status names in rows', (tester) async {
    await open(tester, Routes.swaps('station1'));
    expect(find.text('Swaps today'), findsOneWidget);
    expect(find.textContaining('(Rider)'), findsWidgets);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Rejected, ')));
    await settle(tester);
    expect(find.text('Completed'), findsNothing);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Done, ')));
    await settle(tester);
    expect(find.text('Rejected'), findsNothing);
    expect(find.text('Interrupted'), findsNothing);
  });
}
