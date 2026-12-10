import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

/// True when the platform asks for reduced motion (also used by tests so
/// looping artifact animations do not keep the frame scheduler busy).
bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Artifact `fu` entry animation: fade + translateY 18→0 with a stagger of
/// 0.08 s per [step] (d1…d6).
class FadeUp extends StatefulWidget {
  const FadeUp({super.key, required this.child, this.step = 0, this.duration = BmsMotion.slow, this.dy = 18});

  final Widget child;
  final int step;
  final Duration duration;
  final double dy;

  @override
  State<FadeUp> createState() => _FadeUpState();
}

class _FadeUpState extends State<FadeUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration + Duration(milliseconds: 80 * widget.step),
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Interval(
      (80 * widget.step) / _c.duration!.inMilliseconds,
      1,
      curve: BmsMotion.emphasized,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    builder: (_, child) => Opacity(
      opacity: _a.value,
      child: Transform.translate(offset: Offset(0, widget.dy * (1 - _a.value)), child: child),
    ),
    child: widget.child,
  );
}

/// Artifact `ride` entry: the hero scooter rides in from the right —
/// translateX 70→0 and opacity 0→1 over 1.2 s with
/// `cubic-bezier(.16, 1, .3, 1)`, after a 0.2 s delay. Plays once when shown;
/// under reduced motion it is simply there.
class RideIn extends StatefulWidget {
  const RideIn({super.key, required this.child, this.dx = 70});

  final Widget child;
  final double dx;

  static const delay = Duration(milliseconds: 200);
  static const duration = Duration(milliseconds: 1200);
  static const curve = Cubic(0.16, 1, 0.3, 1);

  @override
  State<RideIn> createState() => _RideInState();
}

class _RideInState extends State<RideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: RideIn.delay + RideIn.duration);
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Interval(
      RideIn.delay.inMilliseconds / (RideIn.delay + RideIn.duration).inMilliseconds,
      1,
      curve: RideIn.curve,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    builder: (_, child) => Opacity(
      opacity: _a.value.clamp(0.0, 1.0),
      child: Transform.translate(offset: Offset(widget.dx * (1 - _a.value), 0), child: child),
    ),
    child: widget.child,
  );
}

/// Drives a looping animation value 0→1 (optionally reversing). Under reduced
/// motion the value is pinned to [still].
class LoopAnimation extends StatefulWidget {
  const LoopAnimation({
    super.key,
    required this.duration,
    required this.builder,
    this.reverse = false,
    this.still = 0,
    this.curve = Curves.linear,
    this.child,
  });

  final Duration duration;
  final bool reverse;
  final double still;
  final Curve curve;
  final Widget? child;
  final Widget Function(BuildContext context, double value, Widget? child) builder;

  @override
  State<LoopAnimation> createState() => _LoopAnimationState();
}

class _LoopAnimationState extends State<LoopAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c
        ..stop()
        ..value = widget.still;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: widget.reverse);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (ctx, child) => widget.builder(ctx, widget.curve.transform(_c.value), child),
    child: widget.child,
  );
}

/// Blinking status dot (`dot` animation: opacity 1↔.3, 1.4 s).
class BlinkDot extends StatelessWidget {
  const BlinkDot({super.key, required this.color, this.size = 6});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => LoopAnimation(
    duration: const Duration(milliseconds: 700),
    reverse: true,
    builder: (_, v, _) => Opacity(
      opacity: 1 - 0.7 * v,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );
}

/// Expanding, fading ring behind a target (`pulse` / `ping`).
class PulseHalo extends StatelessWidget {
  const PulseHalo({
    super.key,
    required this.size,
    required this.color,
    this.duration = const Duration(milliseconds: 2200),
    this.from = 0.4,
    this.to = 2.6,
  });

  final double size;
  final Color color;
  final Duration duration;
  final double from;
  final double to;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LoopAnimation(
      duration: duration,
      curve: Curves.easeOut,
      still: 1,
      builder: (_, v, _) => Transform.scale(
        scale: from + (to - from) * v,
        child: Opacity(
          opacity: reduceMotion(context) ? 0 : (1 - v),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    ),
  );
}

/// Vertical bob used by arrows and callouts (`arrow`: 8 px, 1.2 s).
class Bob extends StatelessWidget {
  const Bob({super.key, required this.child, this.distance = 8, this.duration = const Duration(milliseconds: 600)});
  final Widget child;
  final double distance;
  final Duration duration;

  @override
  Widget build(BuildContext context) => LoopAnimation(
    duration: duration,
    reverse: true,
    curve: Curves.easeInOut,
    child: child,
    builder: (_, v, c) => Transform.translate(offset: Offset(0, distance * v), child: c),
  );
}
