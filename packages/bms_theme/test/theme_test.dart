import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tokens match the artifact palette', () {
    expect(BmsTokens.dark.bg, const Color(0xFF0A0C0F));
    expect(BmsTokens.light.bg, const Color(0xFFEDEFEA));
    expect(BmsTokens.dark.acc, const Color(0xFFC8F560));
  });

  test('tone returns (bg, fg) pairs', () {
    const t = BmsTokens.dark;
    expect(t.tone(BmsTone.bad), (t.badBg, t.bad));
    expect(t.tone(BmsTone.ok), (t.chip, t.accText));
  });

  test('lerp endpoints and copyWith', () {
    expect(BmsTokens.dark.lerp(BmsTokens.light, 0).bg, BmsTokens.dark.bg);
    expect(BmsTokens.dark.lerp(BmsTokens.light, 1).bg, BmsTokens.light.bg);
    expect(BmsTokens.light.copyWith(hero: const Color(0xFF0E1013)).hero, const Color(0xFF0E1013));
  });

  testWidgets('ThemeData exposes the tokens via context.bms', (tester) async {
    late BmsTokens seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: BmsTheme.build(BmsTokens.dark),
        home: Builder(
          builder: (c) {
            seen = c.bms;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen.bg, BmsTokens.dark.bg);
  });
}
