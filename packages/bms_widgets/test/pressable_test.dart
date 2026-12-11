import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: BmsTheme.build(BmsTokens.dark),
  home: Scaffold(body: Center(child: child)),
);

/// Scale currently applied by the pressable that wraps [label].
double _scaleOf(WidgetTester tester, String label) {
  final transform = tester.widget<Transform>(
    find.ancestor(of: find.text(label), matching: find.byType(Transform)).first,
  );
  return transform.transform.storage[0]; // x scale
}

/// Vertical offset (press: +1, hover: -1 / -2) applied by the pressable.
double _dyOf(WidgetTester tester, String label) {
  final ts = tester
      .widgetList<Transform>(find.ancestor(of: find.text(label), matching: find.byType(Transform)))
      .toList();
  return ts.length < 2 ? 0 : ts[1].transform.storage[13];
}

/// Press / hover overlay drawn over the pressable around [label].
Color? _overlayColor(WidgetTester tester, String label) {
  for (final b in tester.widgetList<DecoratedBox>(
    find.ancestor(of: find.text(label), matching: find.byType(DecoratedBox)),
  )) {
    if (b.position == DecorationPosition.foreground) return (b.decoration as BoxDecoration).color;
  }
  return null;
}

double _overlayAlpha(WidgetTester tester, String label) => _overlayColor(tester, label)?.a ?? 0;

/// Scale applied to the (only) BmsIcon on screen.
double _iconScale(WidgetTester tester) {
  final ts = find.descendant(of: find.byType(BmsIcon), matching: find.byType(Transform));
  return ts.evaluate().isEmpty ? 1 : tester.widget<Transform>(ts.first).transform.storage[0];
}

bool _focusRingVisible(WidgetTester tester, String label) => tester
    .widgetList<CustomPaint>(find.ancestor(of: find.text(label), matching: find.byType(CustomPaint)))
    .map((p) => p.foregroundPainter)
    .whereType<CustomPainter>()
    .any((p) => p.runtimeType.toString() == '_FocusRingPainter' && (p as dynamic).visible == true);

/// Holds the pointer past the tap-down delay, then lets the press animation run.
Future<void> _pressFrames(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 120));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Widget _option(String label, VoidCallback onTap) => BmsPressable(
  key: ValueKey(label),
  onTap: onTap,
  child: SizedBox(width: 100, height: 48, child: Center(child: Text(label))),
);

void main() {
  testWidgets('pressing one option scales only that option', (tester) async {
    await tester.pumpWidget(
      _host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [_option('ASAP', () {}), _option('Morning', () {}), _option('Evening', () {})],
        ),
      ),
    );

    final gesture = await tester.startGesture(tester.getCenter(find.text('Morning')));
    await _pressFrames(tester);

    expect(_scaleOf(tester, 'Morning'), closeTo(0.965, 0.001));
    expect(_scaleOf(tester, 'ASAP'), 1);
    expect(_scaleOf(tester, 'Evening'), 1);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(_scaleOf(tester, 'Morning'), 1, reason: 'springs back after release');
  });

  testWidgets('a quick tap still plays the full press, then springs back', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(_option('Reserve', () => taps++)));

    final gesture = await tester.startGesture(tester.getCenter(find.text('Reserve')));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(_scaleOf(tester, 'Reserve'), lessThan(0.97), reason: 'visible within ~100 ms');

    // Press completes (100 ms), then the spring brings it back: past rest
    // within ~120 ms, a slight natural overshoot, then exactly at rest.
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();
    var peak = 0.0;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 25));
      peak = _scaleOf(tester, 'Reserve') > peak ? _scaleOf(tester, 'Reserve') : peak;
    }
    expect(peak, greaterThan(1), reason: 'springy overshoot');
    expect(peak, lessThan(1.01), reason: 'overshoot stays subtle');
    await tester.pumpAndSettle();
    expect(_scaleOf(tester, 'Reserve'), 1);
    expect(taps, 1);
  });

  testWidgets('option keeps its own state when the list around it changes', (tester) async {
    Widget row(List<String> labels) => _host(
      Row(mainAxisSize: MainAxisSize.min, children: [for (final l in labels) _option(l, () {})]),
    );
    await tester.pumpWidget(row(['All', 'Open', 'Assigned']));

    final gesture = await tester.startGesture(tester.getCenter(find.text('Open')));
    await _pressFrames(tester);
    // A filter count changes and an option is inserted before the pressed one.
    await tester.pumpWidget(row(['All', 'New', 'Open', 'Assigned']));
    await tester.pump();

    expect(_scaleOf(tester, 'Open'), closeTo(0.965, 0.001));
    expect(_scaleOf(tester, 'New'), 1, reason: 'the neighbour that took the old slot is not pressed');
    expect(_scaleOf(tester, 'All'), 1);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('keyboard focus rings only the focused button; Enter activates it', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _option('Navigate', () => tapped.add('Navigate')),
            _option('Reserve', () => tapped.add('Reserve')),
          ],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tapped, ['Reserve']);
  });

  testWidgets('disabled pressable ignores presses', (tester) async {
    await tester.pumpWidget(
      _host(
        const BmsPressable(
          child: SizedBox(width: 100, height: 48, child: Center(child: Text('Off'))),
        ),
      ),
    );
    final gesture = await tester.startGesture(tester.getCenter(find.text('Off')));
    await _pressFrames(tester);
    expect(
      find.ancestor(of: find.text('Off'), matching: find.byType(Transform)),
      findsNothing,
      reason: 'no animation',
    );
    expect(_overlayAlpha(tester, 'Off'), 0);
    await gesture.up();
  });

  testWidgets('BmsActionButton shows progress, then success, then continues', (tester) async {
    var finished = false;
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 240,
          child: BmsActionButton(
            label: 'Send report',
            successLabel: 'Sent',
            onPressed: () => Future<bool>.delayed(const Duration(milliseconds: 300), () => true),
            onSuccess: () => finished = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Send report'));
    await tester.pump(const Duration(milliseconds: 260)); // press seen, action starts
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sent'), findsOneWidget);
    expect(finished, isFalse, reason: 'the check is visible before moving on');

    await tester.pump(const Duration(milliseconds: 700));
    expect(finished, isTrue);
  });

  testWidgets('press: 0.965, 1 px down, ~7% darker, icon 0.88 — then a springy release', (tester) async {
    await tester.pumpWidget(
      _host(
        BmsPressable(
          onTap: () {},
          child: const SizedBox(
            width: 120,
            height: 48,
            child: Row(children: [BmsIcon(BmsIcons.check, size: 18), Text('Swap')]),
          ),
        ),
      ),
    );
    expect(_dyOf(tester, 'Swap'), 0);
    expect(_overlayAlpha(tester, 'Swap'), 0);

    final g = await tester.startGesture(tester.getCenter(find.text('Swap')));
    await _pressFrames(tester);
    expect(_scaleOf(tester, 'Swap'), closeTo(0.965, 0.001));
    expect(_dyOf(tester, 'Swap'), closeTo(1, 0.001));
    expect(_overlayAlpha(tester, 'Swap'), closeTo(0.07, 0.002));
    expect(_iconScale(tester), closeTo(0.88, 0.001));

    await g.up();
    var peak = 0.0;
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 25));
      final sc = _scaleOf(tester, 'Swap');
      if (sc > peak) peak = sc;
    }
    expect(peak, greaterThan(1), reason: 'slight natural overshoot');
    expect(peak, lessThan(1.01));
    await tester.pumpAndSettle();
    expect(_scaleOf(tester, 'Swap'), 1);
    expect(_dyOf(tester, 'Swap'), 0);
    expect(_overlayAlpha(tester, 'Swap'), 0);
    expect(_iconScale(tester), 1);
  });

  testWidgets('the tap fires once the press has been seen (press, then bounce back)', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(_option('Reserve', () => taps++)));
    await tester.tap(find.text('Reserve'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(taps, 0, reason: 'still showing the press');
    expect(_scaleOf(tester, 'Reserve'), closeTo(0.965, 0.002));
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(milliseconds: 16)); // real frames, as on a device
    }
    expect(taps, 1, reason: 'fires ~240 ms after a quick tap');
    expect(_scaleOf(tester, 'Reserve'), greaterThan(0.995), reason: 'button is back to full size');
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('a repeat tap while the press is showing is ignored', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(_option('Reserve', () => taps++)));
    await tester.tap(find.text('Reserve'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    expect(taps, 1);
  });

  testWidgets('filters still fire immediately', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        BmsPressable(
          onTap: () => taps++,
          style: BmsPressStyle.filter,
          child: const SizedBox(width: 100, height: 40, child: Center(child: Text('All'))),
        ),
      ),
    );
    await tester.tap(find.text('All'));
    expect(taps, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('filter style keeps the established press (0.96, 10% tint, no movement)', (tester) async {
    await tester.pumpWidget(
      _host(
        BmsPressable(
          onTap: () {},
          style: BmsPressStyle.filter,
          child: const SizedBox(width: 100, height: 40, child: Center(child: Text('Swap'))),
        ),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.text('Swap')));
    await _pressFrames(tester);
    expect(_scaleOf(tester, 'Swap'), closeTo(0.96, 0.001));
    expect(_overlayAlpha(tester, 'Swap'), closeTo(0.10, 0.002));
    expect(
      find.ancestor(of: find.text('Swap'), matching: find.byType(Transform)).evaluate().length,
      1,
      reason: 'scale only, no translate',
    );
    await g.up();
    await tester.pumpAndSettle();
    expect(_scaleOf(tester, 'Swap'), 1);
  });

  testWidgets('reduce motion: no scaling or movement, only the colour change', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BmsTheme.build(BmsTokens.dark),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: Center(child: _option('Swap', () {}))),
        ),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.text('Swap')));
    await _pressFrames(tester);
    expect(find.ancestor(of: find.text('Swap'), matching: find.byType(Transform)), findsNothing);
    expect(_overlayAlpha(tester, 'Swap'), closeTo(0.14, 0.002), reason: 'a clearly visible colour change instead');
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('hover (pointer devices): lifts 1 px, cards 2 px; icon grows to 1.08', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BmsPressable(
              onTap: () {},
              child: const SizedBox(
                width: 120,
                height: 48,
                child: Row(children: [BmsIcon(BmsIcons.check, size: 18), Text('Btn')]),
              ),
            ),
            const SizedBox(height: 40),
            BmsPressable(
              onTap: () {},
              pressedScale: 0.98,
              child: const SizedBox(width: 200, height: 80, child: Center(child: Text('Card'))),
            ),
          ],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Btn')));
    await tester.pumpAndSettle();
    expect(_dyOf(tester, 'Btn'), closeTo(-1, 0.001));
    expect(_iconScale(tester), closeTo(1.08, 0.001));
    expect(_overlayColor(tester, 'Btn'), Colors.white.withValues(alpha: 0.04), reason: 'slightly brighter');

    await mouse.moveTo(tester.getCenter(find.text('Card')));
    await tester.pumpAndSettle();
    expect(_dyOf(tester, 'Btn'), 0);
    expect(_dyOf(tester, 'Card'), closeTo(-2, 0.001));
    await mouse.removePointer();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('hover is off on phones (no stuck hover after a tap)', (tester) async {
    await tester.pumpWidget(_host(_option('Btn', () {})));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Btn')));
    await tester.pumpAndSettle();
    expect(_dyOf(tester, 'Btn'), 0);
    await mouse.removePointer();
  });

  testWidgets('focus outline: keyboard focus only, not on tap', (tester) async {
    await tester.pumpWidget(_host(_option('Reserve', () {})));
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    expect(_focusRingVisible(tester, 'Reserve'), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_focusRingVisible(tester, 'Reserve'), isTrue);
  });

  testWidgets('primary keeps its static lime glow; secondary has none', (tester) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BmsButton(label: 'Pay', expand: false, onPressed: () {}),
            const SizedBox(height: 20),
            BmsButton.secondary(label: 'Later', expand: false, onPressed: () {}),
          ],
        ),
      ),
    );
    List<BoxShadow> shadows(String label) => [
      for (final b in tester.widgetList<DecoratedBox>(
        find.ancestor(of: find.text(label), matching: find.byType(DecoratedBox)),
      ))
        if (b.decoration is BoxDecoration) ...?(b.decoration as BoxDecoration).boxShadow,
    ];
    expect(shadows('Pay'), isNotEmpty);
    expect(shadows('Later'), isEmpty);
  });

  testWidgets('BmsButton ignores a double tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(BmsButton(label: 'Pay', expand: false, onPressed: () => taps++)));
    await tester.tap(find.text('Pay'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    expect(taps, 2, reason: 'a later, deliberate tap still works');
  });

  testWidgets('BmsActionButton failure: error state, shake, then ready to retry', (tester) async {
    var calls = 0;
    var successes = 0;
    Object? failure = 'unset';
    await tester.pumpWidget(
      _host(
        BmsActionButton(
          label: 'Pay now',
          expand: false,
          onPressed: () async {
            calls++;
            await Future<void>.delayed(const Duration(milliseconds: 100));
            if (calls == 1) throw StateError('network');
            return true;
          },
          onFailure: (e) => failure = e,
          onSuccess: () => successes++,
        ),
      ),
    );

    await tester.tap(find.text('Pay now'));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.tap(find.text('Pay now'), warnIfMissed: false); // ignored while processing
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, 1);
    expect(find.text('Try again'), findsOneWidget);
    expect(failure, isA<StateError>());
    final shaken = tester.widget<Transform>(
      find.ancestor(of: find.text('Try again'), matching: find.byType(Transform)).last,
    );
    expect(shaken.transform.getTranslation().x, isNot(0), reason: 'shakes');

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('Pay now'), findsOneWidget, reason: 'resets for a retry');

    await tester.tap(find.text('Pay now'));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(find.text('Done'), findsOneWidget);
    expect(successes, 0, reason: 'navigation waits until success has been shown');
    await tester.pump(const Duration(milliseconds: 700));
    expect(successes, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('switching segments: the previous one deselects at once and never looks pressed', (tester) async {
    var value = 'All';
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 300,
            child: BmsSegmented<String>(
              segments: const [('All', 'All'), ('Swap', 'Swap')],
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );

    Color? fillOf(String label) =>
        (tester
                    .widget<Container>(find.ancestor(of: find.text(label), matching: find.byType(Container)).first)
                    .decoration
                as BoxDecoration?)
            ?.color;
    final unselected = fillOf('Swap');

    await tester.tap(find.text('Swap'));
    await tester.pump();
    expect(value, 'Swap');
    expect(fillOf('All'), unselected, reason: 'no fade through a grey, pressed-looking state');
    expect(_scaleOf(tester, 'All'), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('press starts on finger down (like CSS :active), not ~100 ms later', (tester) async {
    await tester.pumpWidget(_host(_option('Reserve', () {})));
    final g = await tester.startGesture(tester.getCenter(find.text('Reserve')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_scaleOf(tester, 'Reserve'), lessThan(0.985), reason: 'already pressing at 50 ms');
    await tester.pump(const Duration(milliseconds: 60));
    expect(_scaleOf(tester, 'Reserve'), closeTo(0.965, 0.001));
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a button inside a tappable card presses the button, not the card', (tester) async {
    await tester.pumpWidget(
      _host(
        BmsPressable(
          onTap: () {},
          pressedScale: 0.98,
          child: SizedBox(
            width: 260,
            height: 120,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [const Text('Card'), _option('Switch', () {})],
            ),
          ),
        ),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.text('Switch')));
    await _pressFrames(tester);
    expect(_scaleOf(tester, 'Switch'), closeTo(0.965, 0.001));
    expect(_scaleOf(tester, 'Card'), 1, reason: 'card stays put');
    await g.up();
    await tester.pumpAndSettle();

    final g2 = await tester.startGesture(tester.getCenter(find.text('Card')));
    await _pressFrames(tester);
    expect(_scaleOf(tester, 'Card'), closeTo(0.98, 0.001), reason: 'the card itself presses in');
    await g2.up();
    await tester.pumpAndSettle();
  });

  testWidgets('scrolling a list does not trigger the press', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        SizedBox(
          height: 300,
          child: ListView(
            children: [
              for (final l in ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']) _option(l, () => taps++),
            ],
          ),
        ),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.text('B')));
    var minScale = 1.0;
    for (var i = 0; i < 5; i++) {
      await g.moveBy(const Offset(0, -12));
      await tester.pump(const Duration(milliseconds: 8));
      final sc = _scaleOf(tester, 'B');
      if (sc < minScale) minScale = sc;
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(minScale, 1, reason: 'no press flash while scrolling');
    expect(taps, 0);

    await tester.tap(find.text('C')); // a real tap in the list still presses + fires
    await tester.pump(const Duration(milliseconds: 300));
    expect(taps, 1);
    await tester.pumpAndSettle();
  });
}
