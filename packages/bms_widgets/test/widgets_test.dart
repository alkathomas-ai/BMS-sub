import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: BmsTheme.build(BmsTokens.dark),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('BmsButton fires and is disabled while loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(BmsButton(label: 'Report fault', onPressed: () => taps++)));
    await tester.tap(find.text('Report fault'));
    await tester.pump(const Duration(milliseconds: 260)); // tap fires after the press is seen
    expect(taps, 1);

    await tester.pumpWidget(_host(BmsButton(label: 'Report fault', loading: true, onPressed: () => taps++)));
    await tester.tap(find.byType(BmsButton), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('BmsNavBar shows only the active label and reports taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      _host(
        BmsNavBar(
          items: const [
            BmsNavItem(label: 'Stations', icon: BmsIcons.cabinet),
            BmsNavItem(label: 'Alerts', icon: BmsIcons.bell, badge: 2),
          ],
          currentIndex: 0,
          onTap: (i) => tapped = i,
        ),
      ),
    );
    expect(find.text('Stations'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Alerts')));
    await tester.pump(const Duration(milliseconds: 260)); // tap fires after the press is seen
    expect(tapped, 1);
  });

  testWidgets('BmsOtpField completes at the configured length', (tester) async {
    String? code;
    await tester.pumpWidget(_host(BmsOtpField(length: 4, onCompleted: (c) => code = c)));
    await tester.enterText(find.byType(EditableText), '4821');
    expect(code, '4821');
  });

  testWidgets('BmsErrorState offers retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(_host(BmsErrorState(message: 'Could not load', onRetry: () => retried = true)));
    await tester.tap(find.text('Try again'));
    await tester.pump(const Duration(milliseconds: 260)); // tap fires after the press is seen
    expect(retried, isTrue);
  });
}
