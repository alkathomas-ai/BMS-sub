import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/features/charging/presentation/cubit/charging_cubit.dart';
import 'package:rider_app/features/charging/presentation/pages/charging_page.dart';
import 'package:rider_app/features/charging/presentation/widgets/charge_station_sheet.dart';
import 'package:rider_app/features/trip/domain/trip_plan.dart';
import 'package:rider_app/features/trip/presentation/pages/trip_map_pick_page.dart';
import 'package:rider_app/features/trip/presentation/pages/trip_plan_page.dart';
import 'package:rider_app/features/trip/presentation/pages/trip_ready_page.dart';
import 'package:rider_app/features/trip/presentation/pages/trip_route_page.dart';

import '../helpers/harness.dart';

void main() {
  late GetIt g;
  setUp(() async => g = await makeDi());
  tearDown(() => g.reset());

  group('Charge from Home', () {
    testWidgets('detects location, lists chargers best first and charges at the chosen station', (tester) async {
      await pumpRiderApp(tester, g);
      await tapVisible(tester, find.bySemanticsLabel('Charge'));
      expect(find.byType(ChargeStationSheet), findsOneWidget);
      // Detecting state first …
      expect(find.text('Detecting your location…'), findsOneWidget);
      await settle(tester, const Duration(milliseconds: 1600));
      // … then the location and the stations, best (Kaloor Hub) pre-selected.
      expect(find.text('Near Town Hall, Kochi'), findsOneWidget);
      expect(find.text('Start charging at Kaloor Hub'), findsOneWidget);

      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Vyttila Mobility Hub')));
      expect(find.text('Start charging at Vyttila Mobility Hub'), findsOneWidget);
      await tapVisible(tester, find.text('Start charging at Vyttila Mobility Hub'));
      await settle(tester);
      expect(find.byType(ChargeStationSheet), findsNothing);
      final cubit = tester.element(find.byType(ChargingPage)).read<ChargingCubit>();
      expect(cubit.stationId, 'vyttila-hub');
    });

    testWidgets('stations whose chargers are all busy cannot be picked', (tester) async {
      await pumpRiderApp(tester, g);
      await tapVisible(tester, find.bySemanticsLabel('Charge'));
      await settle(tester, const Duration(milliseconds: 1600));
      final busy = find.bySemanticsLabel(RegExp('All chargers busy'));
      expect(busy, findsWidgets);
      await tapVisible(tester, busy.first);
      expect(find.text('Start charging at Kaloor Hub'), findsOneWidget, reason: 'selection unchanged');
    });
  });

  group('Plan trip', () {
    testWidgets('Home → plan → route → ready, with the charge maths on the way', (tester) async {
      await pumpRiderApp(tester, g);
      await tapVisible(tester, find.bySemanticsLabel('Plan trip'));
      expect(find.byType(TripPlanPage), findsOneWidget);
      // Thrissur (76 km) needs a swap on a 68 % pack.
      expect(find.text('You need 1 swap on the way'), findsOneWidget);
      // Aluva Metro (20 km) is covered.
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Aluva Metro')));
      expect(find.text('Your charge covers this trip'), findsOneWidget);
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Thrissur Round')));

      await tapVisible(tester, find.text('Check route and stations'));
      await settle(tester);
      expect(find.byType(TripRoutePage), findsOneWidget);
      expect(find.text('1 swap needed'), findsOneWidget);
      expect(find.text('Hold a pack at Aluva'), findsOneWidget);
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Porter7 · Edappally')));
      expect(find.text('Hold a pack at Edappally'), findsOneWidget);

      await tapVisible(tester, find.text('Hold a pack at Edappally'));
      await settle(tester);
      expect(find.byType(TripReadyPage), findsOneWidget);
      expect(find.text('Swap at Porter7 · Edappally'), findsOneWidget);
      expect(find.text('Start ride'), findsOneWidget);
    });
  });

  group('Plan trip: editing From / To', () {
    Future<void> openPlan(WidgetTester tester) async {
      await pumpRiderApp(tester, g);
      await tapVisible(tester, find.bySemanticsLabel('Plan trip'));
    }

    testWidgets('From and To values line up on the left', (tester) async {
      await openPlan(tester);
      final from = tester.getTopLeft(find.text('Current location · MG Road, Kochi'));
      final to = tester.getTopLeft(find.text('Thrissur Round').first);
      expect(to.dx, from.dx);
    });

    testWidgets('To opens the picker; a suggested place becomes the destination', (tester) async {
      await openPlan(tester);
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^To, Thrissur Round')));
      expect(find.text('Where to?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'lulu');
      await tester.pump();
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Lulu Mall')));
      await settle(tester);
      expect(find.bySemanticsLabel(RegExp('^To, Lulu Mall')), findsOneWidget);
      expect(find.text('Your charge covers this trip'), findsOneWidget);
    });

    testWidgets('Choose on map returns the pinned place', (tester) async {
      await openPlan(tester);
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^To, ')));
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Choose on map')));
      await settle(tester);
      expect(find.byType(TripMapPickPage), findsOneWidget);
      await tapVisible(tester, find.text('Confirm location'));
      await settle(tester);
      expect(find.byType(TripMapPickPage), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^To, (Near |Pinned location)')), findsOneWidget);
    });

    testWidgets('swap exchanges start and destination', (tester) async {
      await openPlan(tester);
      await tapVisible(tester, find.bySemanticsLabel('Swap start and destination'));
      expect(find.bySemanticsLabel(RegExp('^From, Thrissur Round')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^To, MG Road, Kochi')), findsOneWidget);
    });
  });

  group('TripDraft maths', () {
    const trip = TripDraft(); // PK-2041 · 68 % · 54 km in Normal

    test('range scales with riding mode', () {
      expect(trip.rangeKm, 54);
      expect(trip.copyWith(mode: RideMode.eco).rangeKm, greaterThan(54));
      expect(trip.copyWith(mode: RideMode.sport).rangeKm, lessThan(54));
    });

    test('verdict and arrival charge', () {
      expect(trip.coversTrip, isFalse); // Thrissur 76 km
      final aluva = trip.copyWith(destination: 1);
      expect(aluva.coversTrip, isTrue);
      expect(aluva.arrivePct, 43);
    });

    test('only stops before the destination; the furthest is best', () {
      final infopark = trip.copyWith(destination: 2); // 14 km
      expect(infopark.routeStops.map((s) => s.short), ['Kaloor', 'Edappally']);
      expect(infopark.selectedStop.short, 'Edappally');
      expect(trip.bestStop.short, 'Aluva');
      expect(trip.arriveAfterSwapAt(trip.bestStop), inInclusiveRange(28, 31));
    });

    test('picked places: suggestions map to their row, others become custom', () {
      expect(trip.withDestination(TripPlace.suggestions[1]).dest.name, 'Aluva Metro');
      expect(trip.withDestination(TripPlace.suggestions[1]).custom, isNull);
      final lulu = trip.withDestination(TripPlace.suggestions[3]);
      expect(lulu.custom?.name, 'Lulu Mall');
      expect(lulu.dest.km, inInclusiveRange(7, 12));
      // A new start re-measures the suggestions.
      final fromAirport = trip.withStart(TripPlace.suggestions[4]);
      expect(fromAirport.dests.first.km, isNot(76));
    });

    test('durations read like the design', () {
      expect(TripDraft.destinations.first.duration, '2 h 05 min');
      expect(TripDraft.destinations[1].duration, '38 min');
    });
  });

  testWidgets('trip ready without a swap shows no held pack', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TripReadyPage(trip: const TripDraft(destination: 1), now: DateTime(2026, 12, 11, 16, 10)),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pack held for you'.toUpperCase()), findsNothing);
    expect(find.text('Start now · 16:10'), findsOneWidget);
  });
}
