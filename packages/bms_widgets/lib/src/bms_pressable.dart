import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// The artifact's button press feedback: on press the control dips to
/// 96.5% scale, drops 1 px and darkens 7% (fast, 100 ms); on release it
/// springs back with a small overshoot (340 ms). Nothing moves with
/// "reduce motion" on, and a disabled control gives no feedback.
///
/// Two ways to use it:
///  * `BmsPressable(onTap: …, child: …)` replaces a raw `GestureDetector`.
///  * `BmsPressable(enabled: onTap != null, child: InkWell(…))` adds the
///    feedback around a control that already handles its own tap.
class BmsPressable extends StatefulWidget {
  const BmsPressable({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;

  /// When set, the tap is handled here (like a `GestureDetector`).
  final VoidCallback? onTap;

  /// False gives no press feedback. With [onTap] set, a null tap also does.
  final bool enabled;
  final HitTestBehavior behavior;

  /// Scale, offset and brightness at full press (the artifact's `:active`).
  static const pressedScale = 0.965;
  static const pressedDy = 1.0;
  static const pressedBrightness = 0.93;
  static const _pressIn = Duration(milliseconds: 100);
  static const _pressOut = Duration(milliseconds: 340);

  /// The artifact's spring: cubic-bezier(.34, 1.56, .64, 1).
  static const springCurve = Cubic(0.34, 1.56, 0.64, 1);

  @override
  State<BmsPressable> createState() => _BmsPressableState();
}

class _BmsPressableState extends State<BmsPressable> {
  var _down = false;
  Offset? _origin;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    var child = widget.child;
    if (widget.onTap != null) {
      child = GestureDetector(onTap: widget.onTap, behavior: widget.behavior, child: child);
    }
    if (!widget.enabled || MediaQuery.maybeDisableAnimationsOf(context) == true) return child;
    final down = _down;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        _origin = e.position;
        _set(true);
      },
      // A drag past the touch slop is a scroll, not a press.
      onPointerMove: (e) {
        if (_origin != null && (e.position - _origin!).distance > kTouchSlop) _set(false);
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: down ? 1 : 0),
        duration: down ? BmsPressable._pressIn : BmsPressable._pressOut,
        curve: down ? Curves.easeOut : BmsPressable.springCurve,
        child: child,
        builder: (context, t, child) {
          if (t == 0) return child!;
          final scale = 1 - (1 - BmsPressable.pressedScale) * t;
          final dim = t.clamp(0.0, 1.0);
          final b = 1 - (1 - BmsPressable.pressedBrightness) * dim;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(0, BmsPressable.pressedDy * t, 0)..scaleByDouble(scale, scale, 1, 1),
            child: dim == 0
                ? child
                : ColorFiltered(
                    colorFilter: ColorFilter.matrix([b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, 1, 0]),
                    child: child,
                  ),
          );
        },
      ),
    );
  }
}
