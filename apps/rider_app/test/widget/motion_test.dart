import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/widgets/motion.dart';

void main() {
  Widget host({required bool reduce}) => MediaQuery(
    data: MediaQueryData(disableAnimations: reduce),
    child: const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RideIn(child: SizedBox(width: 40, height: 40, child: Text('S1'))),
      ),
    ),
  );

  double dx(WidgetTester tester) => tester
      .widget<Transform>(find.ancestor(of: find.text('S1'), matching: find.byType(Transform)).first)
      .transform
      .storage[12];
  double opacity(WidgetTester tester) =>
      tester.widget<Opacity>(find.ancestor(of: find.text('S1'), matching: find.byType(Opacity)).first).opacity;

  testWidgets('hero scooter rides in from the right (artifact `ride`)', (tester) async {
    await tester.pumpWidget(host(reduce: false));
    expect(dx(tester), 70, reason: 'starts 70 px to the right');
    expect(opacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 150));
    expect(dx(tester), 70, reason: 'waits the 0.2 s delay');

    await tester.pump(const Duration(milliseconds: 350)); // 0.3 s into the ride
    expect(dx(tester), inExclusiveRange(0, 30), reason: 'fast start (ease-out)');
    expect(opacity(tester), greaterThan(0.5));

    await tester.pump(const Duration(milliseconds: 1000)); // past 1.4 s
    expect(dx(tester), 0);
    expect(opacity(tester), 1);
  });

  testWidgets('reduced motion: the scooter is simply there', (tester) async {
    await tester.pumpWidget(host(reduce: true));
    await tester.pump();
    expect(dx(tester), 0);
    expect(opacity(tester), 1);
  });
}
