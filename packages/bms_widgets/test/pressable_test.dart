import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child, {bool disableAnimations = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  double scaleOf(WidgetTester tester) {
    final t = tester.widget<Transform>(
      find.descendant(of: find.byType(BmsPressable), matching: find.byType(Transform)).first,
    );
    return t.transform.storage[0];
  }

  testWidgets('dips on press and springs back on release', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        BmsPressable(
          onTap: () => taps++,
          child: const SizedBox(key: Key('b'), width: 100, height: 50),
        ),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.byKey(const Key('b'))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(scaleOf(tester), closeTo(BmsPressable.pressedScale, 0.001));
    await g.up();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.descendant(of: find.byType(BmsPressable), matching: find.byType(ColorFiltered)), findsNothing);
    expect(taps, 1);
  });

  testWidgets('a drag past the slop cancels the press', (tester) async {
    await tester.pumpWidget(
      host(
        BmsPressable(
          onTap: () {},
          child: const SizedBox(key: Key('b'), width: 100, height: 50),
        ),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.byKey(const Key('b'))));
    await g.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.descendant(of: find.byType(BmsPressable), matching: find.byType(ColorFiltered)), findsNothing);
    await g.up();
  });

  testWidgets('BmsButton presses, a disabled one does not, reduce motion does not', (tester) async {
    await tester.pumpWidget(host(BmsButton(label: 'Go', onPressed: () {}, expand: false)));
    final g = await tester.startGesture(tester.getCenter(find.text('Go')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(scaleOf(tester), lessThan(1));
    await g.up();
    await tester.pump(const Duration(milliseconds: 600));

    await tester.pumpWidget(host(const BmsButton(label: 'Go', expand: false)));
    final d = await tester.startGesture(tester.getCenter(find.text('Go')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.descendant(of: find.byType(BmsPressable), matching: find.byType(Transform)), findsNothing);
    await d.up();

    await tester.pumpWidget(host(BmsButton(label: 'Go', onPressed: () {}, expand: false), disableAnimations: true));
    final r = await tester.startGesture(tester.getCenter(find.text('Go')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.descendant(of: find.byType(BmsPressable), matching: find.byType(ColorFiltered)), findsNothing);
    await r.up();
  });
}
