import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/motion.dart';

/// Decorative sign-in illustration: canopy, two cabinets (one with a
/// faulted slot), a kiosk and a floating bolt badge (spec §3.1).
class SignInHero extends StatelessWidget {
  const SignInHero({super.key});

  static const _cab1 = [0.9, 0.7, 1.0, 0.4, 0.8, 0.0, 0.95, 0.6];
  static const _cab2 = [0.85, 1.0, 0.3, 0.7, 0.9, 0.75, 0.0, 0.8];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ExcludeSemantics(
      child: Container(
        height: 210,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: t.hero,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: t.hLine),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -40,
              top: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [t.glow, t.glow.withValues(alpha: 0)]),
                ),
              ),
            ),
            Positioned(left: 22, right: 22, top: 22, height: 12, child: _bar(t.hTint, 6)),
            Positioned(left: 34, top: 34, bottom: 20, width: 6, child: _bar(t.hTint, 3)),
            Positioned(right: 34, top: 34, bottom: 20, width: 6, child: _bar(t.hTint, 3)),
            Positioned(left: 22, right: 22, bottom: 16, height: 4, child: _bar(t.hTint, 2)),
            Positioned(
              left: 56,
              bottom: 20,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 12,
                children: [
                  const _Cabinet(levels: _cab1),
                  const _Cabinet(levels: _cab2, faulted: 3),
                  Container(
                    width: 28,
                    height: 84,
                    padding: const EdgeInsets.only(top: 10),
                    alignment: Alignment.topCenter,
                    decoration: BoxDecoration(
                      color: t.hTint,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4)),
                    ),
                    child: Container(
                      width: 14,
                      height: 10,
                      decoration: BoxDecoration(color: t.hRing, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 24,
              top: 46,
              child: _FloatingBadge(color: t.acc, glow: t.glow, fg: t.onAcc),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(Color c, double r) => DecoratedBox(
    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(r)),
  );
}

class _Cabinet extends StatelessWidget {
  const _Cabinet({required this.levels, this.faulted});
  final List<double> levels;
  final int? faulted;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: 88,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: t.hTint,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(4)),
      ),
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          for (var i = 0; i < levels.length; i++)
            Container(
              width: 33.5,
              height: 22,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: t.hero, borderRadius: BorderRadius.circular(5)),
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: i == faulted ? 1 : levels[i],
                widthFactor: 1,
                child: Pulse(
                  enabled: i == faulted,
                  color: t.bad,
                  radius: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i == faulted ? t.bad : (levels[i] >= 0.5 ? t.hRing : t.warn),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// `float` badge: bobs 6px up and down.
class _FloatingBadge extends StatefulWidget {
  const _FloatingBadge({required this.color, required this.glow, required this.fg});
  final Color color;
  final Color glow;
  final Color fg;

  @override
  State<_FloatingBadge> createState() => _FloatingBadgeState();
}

class _FloatingBadgeState extends State<_FloatingBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: widget.glow, offset: const Offset(0, 10), blurRadius: 30)],
      ),
      child: BmsIcon(BmsIcons.bolt, size: 24, color: widget.fg),
    );
    if (reduceMotion(context)) {
      if (_c.isAnimating) _c.stop();
      return badge;
    }
    if (!_c.isAnimating) _c.repeat(reverse: true);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, c) => Transform.translate(offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)), child: c),
      child: badge,
    );
  }
}
