import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:rider_app/app/routes.dart';
import 'package:rider_app/features/swap/presentation/widgets/swap_explainer.dart';

import '../helpers/harness.dart';

void main() {
  late GetIt g;
  setUp(() async => g = await makeDi());
  tearDown(() => g.reset());

  testWidgets('"How your swap works": bay labels never overlap the battery packs', (tester) async {
    await pumpRiderApp(tester, g, initialLocation: Routes.swapStart('kaloor-hub', from: Routes.home));
    final card = find.byType(SwapExplainerCard);
    expect(card, findsOneWidget);

    final labels = find.descendant(of: card, matching: find.textContaining('·'));
    final packs = find.descendant(
      of: card,
      matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_MiniPack'),
    );
    expect(labels, findsNWidgets(4), reason: 'C2·8, C1·5 and the pickup / return bays');
    expect(packs, findsWidgets);

    for (final l in tester.widgetList<Text>(labels)) {
      final lr = tester.getRect(find.text(l.data!));
      for (final e in packs.evaluate()) {
        final pr = tester.getRect(find.byWidget(e.widget));
        expect(lr.overlaps(pr), isFalse, reason: '"${l.data}" overlaps a pack ($lr vs $pr)');
      }
    }
  });
}
