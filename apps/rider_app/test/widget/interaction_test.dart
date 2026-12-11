import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';
import 'package:rider_app/core/rider_tokens.dart';
import 'package:rider_app/core/widgets/rider_widgets.dart';
import 'package:rider_app/features/account/domain/rider_profile_repository.dart';
import 'package:rider_app/features/reservation/presentation/pages/reservation_page.dart';
import 'package:rider_app/features/support/domain/support_models.dart';

import '../helpers/harness.dart';

void main() {
  late GetIt g;
  setUp(() async => g = await makeDi());
  tearDown(() => g.reset());

  testWidgets('door report says where it happened, sends without errors and lists the location', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.support);
    await tapVisible(tester, find.text(IssueCategory.doorDidNotOpen.label).first);
    await settle(tester);

    final send = find.text('Send report');
    expect(send.hitTestable(), findsOneWidget, reason: 'not covered by the floating nav bar');
    expect(find.text('Cancel').hitTestable(), findsOneWidget);
    expect(find.text('Pick the cabinet to send this report'), findsOneWidget, reason: 'a door needs its cabinet');

    // Station is pre-picked (where the rider last swapped); pick cabinet + bay.
    await tapVisible(tester, find.bySemanticsLabel(RegExp(r'^C1\b')).first);
    await tapVisible(tester, find.bySemanticsLabel('Bay 2').first);
    await tester.enterText(find.byType(TextField), 'Paid, door stayed shut');
    await tester.pump();
    expect(find.textContaining('C1 · Bay 2'), findsWidgets);

    await tapVisible(tester, send);
    await settle(tester);
    expect(send, findsNothing, reason: 'sheet closed after the success state');
    expect(find.textContaining('C1 · Bay 2'), findsWidgets, reason: 'ticket card shows where');
  });

  testWidgets('callback slots keep independent press state', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.support);
    final morning = find.bySemanticsLabel(RegExp('^Morning'));
    await tester.ensureVisible(morning);
    await tester.pump();

    final gesture = await tester.startGesture(tester.getCenter(morning));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    double scaleOf(String label) => tester
        .widget<Transform>(find.ancestor(of: find.text(label), matching: find.byType(Transform)).first)
        .transform
        .storage[0];
    expect(scaleOf('Morning'), lessThan(1));
    expect(scaleOf('ASAP'), 1);
    expect(scaleOf('Afternoon'), 1);
    await gesture.up();
    await settle(tester);
  });

  testWidgets('home stats are information only and show the last swap', (tester) async {
    await pumpRiderApp(tester, g);
    expect(find.text('last swap'), findsOneWidget);
    expect(find.textContaining('/mo'), findsNothing);
    for (final label in ['range', 'health', 'last swap', 'wallet']) {
      expect(
        find.ancestor(of: find.text(label), matching: find.byType(BmsPressable)),
        findsNothing,
        reason: '$label tile must not be tappable',
      );
    }
  });

  testWidgets('edit profile saves the new name', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.account);
    await tapVisible(tester, find.bySemanticsLabel('Edit profile'));
    await tester.enterText(find.byType(TextField), 'Arjun K Menon');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 50));
    await settle(tester);
    expect(find.text('Save'), findsNothing, reason: 'sheet closed after saving');
    final saved = await g<RiderProfileRepository>().profile();
    expect(saved.valueOrNull!.rider.fullName, 'Arjun K Menon');
  });

  testWidgets('Reserve on the home card shows its press and bounce, then navigates', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.home);
    final reserve = find.text('Reserve').first;
    await tester.ensureVisible(reserve);
    await tester.pump();

    final gesture = await tester.startGesture(tester.getCenter(reserve));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 100));
    final overlay = tester
        .widgetList<DecoratedBox>(find.ancestor(of: reserve, matching: find.byType(DecoratedBox)))
        .firstWhere((b) => b.position == DecorationPosition.foreground);
    expect((overlay.decoration as BoxDecoration).color?.a, greaterThan(0), reason: 'pressed look while held');
    expect(find.byType(ReservationPage), findsNothing);

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(ReservationPage), findsNothing, reason: 'the spring-back is seen first');
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(ReservationPage), findsOneWidget, reason: 'then it navigates (~140 ms after release)');
    await settle(tester);
  });

  testWidgets('the whole scooter card is the tap target for battery details', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.home);
    final card = find.bySemanticsLabel(RegExp('Battery details'));
    expect(card, findsOneWidget);
    await tapVisible(tester, card);
    expect(find.textContaining('Battery · Pack'), findsOneWidget);
  });

  testWidgets('top-up: invalid amount shows the failure state; valid one shows Added, then closes', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.wallet);
    await tapVisible(tester, find.text('+ Top up'));

    await tester.enterText(find.byType(TextField), '50');
    await tester.pump();
    await tester.tap(find.text('Add ₹50'));
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('Check the amount'), findsOneWidget);
    expect(find.text('Minimum top-up is ₹100'), findsOneWidget);
    await settle(tester, const Duration(milliseconds: 1600));
    expect(find.text('Add ₹50'), findsOneWidget, reason: 'resets for a retry');

    await tester.enterText(find.byType(TextField), '500');
    await tester.pump();
    await tester.tap(find.text('Add ₹500'));
    await tester.pump(const Duration(milliseconds: 260));
    var sawAdded = false;
    for (var i = 0; i < 20 && !sawAdded; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      sawAdded = find.text('Added').evaluate().isNotEmpty;
    }
    expect(sawAdded, isTrue, reason: 'success shown before the sheet closes');
    expect(find.text('Added'), findsOneWidget);
    await settle(tester);
    expect(find.text('Added'), findsNothing, reason: 'sheet closed after success');
  });

  testWidgets('appearance sheet restyles itself when the theme is switched', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.account);
    await tapVisible(tester, find.text('Appearance').first);

    Color sheetColor() {
      final box = tester.widget<AnimatedContainer>(
        find.ancestor(of: find.byType(SheetHandle), matching: find.byType(AnimatedContainer)).first,
      );
      return (box.decoration! as BoxDecoration).color!;
    }

    Color titleColor() => tester.widget<Text>(find.text('Appearance').last).style!.color!;

    await tapVisible(tester, find.text('Dark').last);
    final dark = (sheetColor(), titleColor());
    await tapVisible(tester, find.text('Light').last);
    final light = (sheetColor(), titleColor());

    expect(light.$1, isNot(dark.$1), reason: 'sheet background follows the theme');
    expect(light.$2, isNot(dark.$2), reason: 'sheet text follows the theme');
    expect(light.$1, RiderTokens.light.sheet);
    expect(dark.$1, RiderTokens.dark.sheet);
  });
}
