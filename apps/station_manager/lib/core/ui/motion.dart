import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

/// True when the platform asks for reduced motion (all decorative loops off).
bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// `fu` entrance: fade + translateY 18→0 with the artifacts' stagger (`d1..d5`).
class FadeUp extends StatelessWidget {
  const FadeUp({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = 80.0 * index;
    final total = 900 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total.round()),
      curve: Interval(delay / total, 1, curve: BmsMotion.emphasized),
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}

/// `pulse`: an outward ring (0 → 9px) in [color] fading out, 1.6 s loop.
class Pulse extends StatefulWidget {
  const Pulse({
    super.key,
    required this.child,
    required this.color,
    this.radius = 14,
    this.circle = false,
    this.enabled = true,
  });
  final Widget child;
  final Color color;
  final double radius;
  final bool circle;
  final bool enabled;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.enabled && !reduceMotion(context);
    if (!on) {
      if (_c.isAnimating) _c.stop();
      return widget.child;
    }
    if (!_c.isAnimating) _c.repeat();
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final v = Curves.easeOut.transform(_c.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.circle ? null : BorderRadius.circular(widget.radius),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: widget.color.a * (1 - v)),
                spreadRadius: 9 * v,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// `chg`: opacity 0.55 ↔ 1, 1.6 s loop (charging fills, reconnecting dots).
class Blink extends StatefulWidget {
  const Blink({super.key, required this.child, this.enabled = true});
  final Widget child;
  final bool enabled;

  @override
  State<Blink> createState() => _BlinkState();
}

class _BlinkState extends State<Blink> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.enabled && !reduceMotion(context);
    if (!on) {
      if (_c.isAnimating) _c.stop();
      return widget.child;
    }
    if (!_c.isAnimating) _c.repeat(reverse: true);
    return FadeTransition(
      opacity: Tween(begin: 0.55, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// `grow`: scaleX 0 → 1 from the left (progress bars).
class GrowX extends StatelessWidget {
  const GrowX({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: const Interval(0.21, 1, curve: BmsMotion.emphasized),
      builder: (_, v, c) => Transform.scale(scaleX: v, alignment: Alignment.centerLeft, child: c),
      child: child,
    );
  }
}
