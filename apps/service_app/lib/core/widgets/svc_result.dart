import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import 'svc_screen.dart';

/// Full-screen result overlay (spec §3 "Success overlay"): 120px glow around
/// an 84px icon (circle or r26 square), title, body, extra content, CTAs.
class SvcResultView extends StatelessWidget {
  const SvcResultView({
    super.key,
    required this.title,
    required this.body,
    this.icon = BmsIcons.check,
    this.tone = BmsTone.ok,
    this.square = false,
    this.children = const [],
    this.actions = const [],
    this.topAligned = false,
  });

  final String title;
  final String body;
  final String icon;

  /// ok = `t.acc` fill; warn / bad use the tone colour.
  final BmsTone tone;
  final bool square;
  final List<Widget> children;
  final List<Widget> actions;
  final bool topAligned;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (glow, fill, fg) = switch (tone) {
      BmsTone.warn => (t.warnBg, t.warn, t.onBad),
      BmsTone.bad => (t.badBg, t.bad, t.onBad),
      _ => (t.glow, t.acc, t.onAcc),
    };
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final iconWidget = TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0.85, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: BmsMotion.emphasized,
      builder: (_, s, c) => Transform.scale(scale: s, child: c),
      child: SizedBox.square(
        dimension: 120,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [glow, glow.withValues(alpha: 0)]),
          ),
          child: Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: fill,
                shape: square ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: square ? BorderRadius.circular(26) : null,
              ),
              alignment: Alignment.center,
              child: BmsIcon(icon, size: 40, color: fg, strokeWidth: 2.6),
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, topAligned ? 58 : 28, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - (topAligned ? 82 : 52)),
              child: Column(
                mainAxisAlignment: topAligned ? MainAxisAlignment.start : MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: iconWidget),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    child: Text(title, textAlign: TextAlign.center, style: SvcText.h1(26, t.text)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: SvcText.s(15, color: t.mute, height: 1.5),
                  ),
                  for (final w in children) ...[const SizedBox(height: 18), w],
                  if (actions.isNotEmpty) const SizedBox(height: 28),
                  for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(height: 10), a],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
