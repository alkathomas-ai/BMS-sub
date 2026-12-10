import 'dart:async';

import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// How a [BmsPressable] reacts to touch.
enum BmsPressStyle {
  /// The app-wide press, hover and focus feedback (see [BmsPressable]).
  standard,

  /// Filter options (filter chips, segmented filters, filter tabs) keep their
  /// established feedback: scale 0.96, a 10% tint, a 70 ms press and a quick
  /// spring back; icons dip slightly. No hover lift.
  filter,
}

/// Wraps any tappable surface with the shared BMS interaction feedback, so
/// every button, link, row, card, chip, tab, icon button and radio option in
/// every app reacts the same way. Build new tappables on this (or on
/// [BmsTap] / [BmsButton], which use it) and they get it for free.
///
/// **Press** (on finger down, like CSS `:active`; inside a scrollable a touch
/// waits 50 ms or for release, so starting a scroll never flashes a press;
/// moving past the touch slop cancels it): scales to [pressedScale] (0.965; ~0.98 for whole
/// cards and wide rows), moves down 1 px and darkens ~7%, over 100 ms with
/// `cubic-bezier(0.2, 0, 0.4, 1)`. [BmsIcon]s inside scale to 0.88.
///
/// **Release:** springs back over ~340 ms with a slight overshoot
/// (`cubic-bezier(0.34, 1.56, 0.64, 1)`); movement and the tint ease out over
/// 300 ms (`cubic-bezier(0.22, 1, 0.36, 1)`); icons spring back over 300 ms.
/// A quick tap still plays the whole press. The tap fires once the press has
/// been seen: when the spring-back has brought the button back to full size
/// ([tapAfterRelease] into the release; ~240 ms after touch for a quick tap),
/// so a new page never covers the press. Repeat taps meanwhile are ignored.
///
/// **Hover** (only on devices with a real pointer: web / desktop): lifts 1 px
/// (2 px for cards), brightens ~4% and icons grow to 1.08×.
///
/// **Keyboard focus:** a 2 px `#C8F560` outline 3 px outside the shape, shown
/// for keyboard / accessibility focus only, never on tap. Enter and Space
/// activate it (with a short press pulse).
///
/// **Reduced motion** (system setting — on Android also when animations are
/// switched off in developer options): no scaling or movement; the tint
/// alone carries the feedback and is doubled (~14%) so it stays visible.
///
/// **Disabled** (no [onTap] / [onLongPress]): no animation; with
/// [disabledCursor] web shows a not-allowed cursor.
///
/// **Primary actions** ([glow]): a static soft lime glow, and a light haptic
/// tap on press on phones.
///
/// Only transform, offset and an overlay colour animate, so layout around
/// the control never moves.
///
/// Every instance owns its own state; in lists of options give each one a key
/// (e.g. `ValueKey(value)`) so state stays with its option when the list
/// changes. Selection is not an interaction state: callers show "selected"
/// with their own fill / border / check.
class BmsPressable extends StatefulWidget {
  const BmsPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.circle = false,
    this.decoration,
    this.pressedScale = 0.965,
    this.focusRing = true,
    this.inkColor,
    this.glow = false,
    this.style = BmsPressStyle.standard,
    this.disabledCursor = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Shape of the tint, focus ring and [decoration] (ignored when [circle]).
  final BorderRadius borderRadius;
  final bool circle;

  /// Optional background painted under the content (colour, border, shadow…).
  final BoxDecoration? decoration;

  /// Scale while pressed: 0.965 for buttons, ~0.98 for whole cards and wide
  /// rows (which also lift 2 px on hover). 1 disables scaling and movement.
  final double pressedScale;
  final bool focusRing;

  /// Overlay colour for the press darkening. Defaults to black.
  final Color? inkColor;

  /// Primary action: soft lime glow + light haptic on press.
  final bool glow;

  final BmsPressStyle style;

  /// Show a not-allowed cursor (web / desktop) while disabled.
  final bool disabledCursor;

  /// How far into the spring-back the tap fires: the button is back at full
  /// size (starting its small overshoot), so the whole press has been seen
  /// before a new screen or sheet covers it.
  static const tapAfterRelease = Duration(milliseconds: 140);

  /// Press-in time.
  static const pressDuration = Duration(milliseconds: 100);

  /// Spring-back time (scale); movement, tint and icons settle in 300 ms.
  static const releaseDuration = Duration(milliseconds: 340);
  static const settleDuration = Duration(milliseconds: 300);
  static const hoverDuration = Duration(milliseconds: 300);

  static const pressCurve = Cubic(0.2, 0, 0.4, 1);
  static const springCurve = Cubic(0.34, 1.56, 0.64, 1);
  static const easeOutCurve = Cubic(0.22, 1, 0.36, 1);

  /// Keyboard focus outline colour.
  static const focusColor = Color(0xFFC8F560);

  @override
  State<BmsPressable> createState() => _BmsPressableState();
}

class _BmsPressableState extends State<BmsPressable> with TickerProviderStateMixin {
  // Linear time driver of the press: 0 → 1 while pressing; while releasing
  // it runs 1 → 0 and the eased channels (below) are derived from it.
  late final AnimationController _press = AnimationController.unbounded(vsync: this);
  late final AnimationController _hover = AnimationController(vsync: this, duration: BmsPressable.hoverDuration);
  late final _Channels _channels = _Channels(_press, () => _releasing, widget.style);
  bool _releasing = false;
  bool _down = false;
  bool _sawDown = false;
  bool _focused = false;

  // Finger-down tracking (standard style): the press starts on pointer down,
  // like CSS :active, instead of waiting ~100 ms for the tap-down event.
  // Only the innermost pressable under a finger reacts (a button inside a
  // tappable card presses the button, not the card).
  static final Map<int, _BmsPressableState> _owners = {};
  int? _pointer;
  Offset? _downAt;
  Timer? _startTimer;
  Timer? _tapTimer; // deferred onTap (see _handleTap)

  /// Inside a scrollable a touch waits this long (or for release) before
  /// pressing, so starting to scroll a list doesn't flash a press.
  static const _scrollGrace = Duration(milliseconds: 50);

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;
  bool get _legacy => widget.style == BmsPressStyle.filter;

  @override
  void didUpdateWidget(BmsPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    _channels.style = widget.style;
    if (!_enabled) {
      _down = false;
      _focused = false;
      _releasing = false;
      _press.value = 0;
      _hover.value = 0;
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _tapTimer?.cancel();
    _owners.removeWhere((_, owner) => owner == this);
    _press.dispose();
    _hover.dispose();
    super.dispose();
  }

  TickerFuture _pressIn() {
    if (_legacy) {
      final d = Duration(microseconds: (70000 * (1 - _press.value.clamp(0.0, 1.0))).round());
      return _press.animateTo(1, duration: d, curve: Curves.easeOut);
    }
    if (_releasing) {
      // Re-pressed mid-release: continue from what is on screen now.
      _press.value = _channels.shift.clamp(0.0, 1.0);
      _releasing = false;
    }
    final d = Duration(microseconds: (100000 * (1 - _press.value.clamp(0.0, 1.0))).round());
    return _press.animateTo(1, duration: d);
  }

  TickerFuture _release() {
    if (_legacy) {
      final f = _press.animateWith(
        SpringSimulation(const SpringDescription(mass: 1, stiffness: 520, damping: 24), _press.value, 0, 0),
      );
      f.then((_) {
        if (mounted && !_down) _press.value = 0;
      });
      return f;
    }
    _releasing = true;
    final f = _press.animateTo(0, duration: BmsPressable.releaseDuration);
    f.then((_) {
      if (mounted && !_down) _releasing = false;
    });
    return f;
  }

  Future<void> _onHighlight(bool down) async {
    if (!mounted || down == _down) return;
    _down = down;
    if (down) {
      _sawDown = true;
      if (widget.glow && !kIsWeb) unawaited(HapticFeedback.lightImpact());
      await _pressIn().orCancel.catchError((_) {});
      return;
    }
    // Quick tap: finish the press first so it is always seen, then release.
    if (_press.value < 1 && !_releasing) await _pressIn().orCancel.catchError((_) {});
    if (mounted && !_down) await _release().orCancel.catchError((_) {});
  }

  void _pointerDown(PointerDownEvent e) {
    if (!_enabled || _owners.containsKey(e.pointer)) return; // an inner pressable owns it
    _owners[e.pointer] = this;
    _pointer = e.pointer;
    _downAt = e.position;
    final scrolling = e.kind == PointerDeviceKind.touch && Scrollable.maybeOf(context) != null;
    if (scrolling) {
      _startTimer = Timer(_scrollGrace, () => _onHighlight(true));
    } else {
      _onHighlight(true);
    }
  }

  void _pointerMove(PointerMoveEvent e) {
    final at = _downAt;
    if (e.pointer == _pointer && at != null && (e.position - at).distance > kTouchSlop) {
      _pointerEnd(e.pointer, cancelled: true); // it's a scroll / drag, not a tap
    }
  }

  void _pointerEnd(int pointer, {bool cancelled = false}) {
    if (pointer != _pointer) return;
    _owners.remove(pointer);
    _pointer = null;
    _downAt = null;
    final pending = _startTimer?.isActive ?? false;
    _startTimer?.cancel();
    if (pending) {
      if (cancelled) return; // never started: nothing to undo
      _onHighlight(true); // a quick tap inside a list still shows the press
    }
    _onHighlight(false);
  }

  void _handleTap() {
    final onTap = widget.onTap;
    if (onTap == null) return;
    // Keyboard / accessibility activation: a short press pulse.
    if (!_sawDown && !_down) {
      _pressIn().then((_) {
        if (mounted && !_down) _release();
      });
    }
    _sawDown = false;
    if (_legacy) return onTap(); // filters: immediate, as before
    // Let the press be seen before anything covers the button (a new page
    // would hide it instantly): finish the press-in, start the spring-back,
    // and fire once the button has bounced back to full size. Quick tap:
    // ~240 ms after touch. Repeat taps meanwhile are ignored.
    if (_tapTimer?.isActive ?? false) return;
    final v = _press.value.clamp(0.0, 1.0);
    final bounce = BmsPressable.tapAfterRelease.inMicroseconds;
    final wait = _releasing
        ? bounce - ((1 - v) * BmsPressable.releaseDuration.inMicroseconds).round()
        : ((1 - v) * BmsPressable.pressDuration.inMicroseconds).round() + bounce;
    if (wait <= 0) return onTap();
    _tapTimer = Timer(Duration(microseconds: wait), () {
      if (mounted) onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final enabled = _enabled;
    final shape = widget.circle ? BoxShape.circle : BoxShape.rectangle;
    final radius = widget.circle ? null : widget.borderRadius;
    final glow = widget.glow;
    final legacy = _legacy;
    final hoverable =
        kIsWeb || !(defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
    final reduceMotion = !legacy && MediaQuery.maybeDisableAnimationsOf(context) == true;
    final fill = widget.decoration?.color;
    final legacyInk =
        widget.inkColor ??
        (fill != null && fill.a > 0.5 && fill.computeLuminance() > 0.35 ? const Color(0xFF000000) : t.text);
    final ink = widget.inkColor ?? const Color(0xFF000000);
    final card = widget.pressedScale >= 0.975;

    Widget content = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onTap == null ? null : _handleTap,
        onLongPress: widget.onLongPress,
        borderRadius: radius,
        customBorder: widget.circle ? const CircleBorder() : null,
        // Material's ink is off: the press is drawn below from our own
        // animation so it ends exactly with the release (no lingering ripple,
        // no grey tap highlight).
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        // Filters keep the tap-down trigger; standard uses the pointer
        // listener below (press on finger down).
        onHighlightChanged: legacy ? _onHighlight : null,
        onHover: (v) {
          if (!mounted || !hoverable || !enabled) return;
          v ? _hover.forward() : _hover.reverse();
        },
        onFocusChange: (v) {
          if (mounted && v != _focused) setState(() => _focused = v);
        },
        child: BmsPressMotion(
          animation: _channels.iconPress,
          hover: _hover,
          style: widget.style,
          reduceMotion: reduceMotion,
          child: widget.child,
        ),
      ),
    );

    // Darkening (press) + brightening (hover), clipped to the shape.
    content = AnimatedBuilder(
      animation: Listenable.merge([_press, _hover]),
      child: content,
      builder: (context, child) {
        final Color? overlay;
        if (legacy) {
          final a = 0.05 * _hover.value + 0.10 * _press.value.clamp(0.0, 1.0);
          overlay = a == 0 ? null : legacyInk.withValues(alpha: a);
        } else {
          // Reduced motion: no movement, so the colour change carries the
          // feedback on its own and is made clearly visible.
          final dark = (reduceMotion ? 0.14 : 0.07) * _channels.tint;
          final light = 0.04 * BmsPressable.easeOutCurve.transform(_hover.value) * (1 - _channels.tint);
          overlay = dark > 0
              ? ink.withValues(alpha: dark)
              : light > 0
              ? Colors.white.withValues(alpha: light)
              : null;
        }
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(shape: shape, borderRadius: radius, color: overlay),
          child: child,
        );
      },
    );

    if (widget.decoration != null || glow) {
      final base = widget.decoration ?? const BoxDecoration();
      content = DecoratedBox(
        decoration: base.copyWith(
          shape: shape,
          borderRadius: radius,
          boxShadow:
              base.boxShadow ??
              (glow
                  ? [
                      BoxShadow(color: t.acc.withValues(alpha: 0.38), blurRadius: 18, offset: const Offset(0, 6)),
                      BoxShadow(color: t.acc.withValues(alpha: 0.18), blurRadius: 4, offset: const Offset(0, 1)),
                    ]
                  : null),
        ),
        child: content,
      );
    }

    if (widget.focusRing && enabled) {
      // Keyboard / accessibility focus only — not when focus follows a tap.
      final keyboard = FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
      content = CustomPaint(
        foregroundPainter: legacy
            ? _FocusRingPainter.legacy(
                visible: _focused,
                circle: widget.circle,
                radius: widget.borderRadius,
                ring: t.acc,
                edge: t.accText,
              )
            : _FocusRingPainter(
                visible: _focused && keyboard,
                circle: widget.circle,
                radius: widget.borderRadius,
                ring: BmsPressable.focusColor,
              ),
        child: content,
      );
    }

    if (!enabled) {
      return widget.disabledCursor && hoverable
          ? MouseRegion(cursor: SystemMouseCursors.forbidden, child: content)
          : content;
    }
    if (!legacy) {
      content = Listener(
        onPointerDown: _pointerDown,
        onPointerMove: _pointerMove,
        onPointerUp: (e) => _pointerEnd(e.pointer),
        onPointerCancel: (e) => _pointerEnd(e.pointer, cancelled: true),
        child: content,
      );
    }
    if (reduceMotion || widget.pressedScale >= 1) return content;

    return AnimatedBuilder(
      animation: Listenable.merge([_press, _hover]),
      child: content,
      builder: (context, child) {
        if (legacy) {
          // Filters keep their 0.96 unless a caller chose another scale.
          final target = widget.pressedScale == 0.965 ? 0.96 : widget.pressedScale;
          final v = _press.value.clamp(-0.5, 1.0);
          return Transform.scale(scale: 1 - (1 - target) * v, child: child);
        }
        final scale = 1 - (1 - widget.pressedScale) * _channels.scale;
        final shift = _channels.shift;
        final lift = (card ? 2.0 : 1.0) * BmsPressable.easeOutCurve.transform(_hover.value);
        final dy = 1.0 * shift - lift * (1 - shift.clamp(0.0, 1.0));
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}

/// Eased press channels derived from the linear press driver: 1 = fully
/// pressed, 0 = at rest (scale and icon go briefly below 0 on release — the
/// overshoot).
class _Channels {
  _Channels(this._t, this._releasing, this.style);
  final AnimationController _t;
  final bool Function() _releasing;
  BmsPressStyle style;

  // Release progress (0 → 1) over the 340 ms release.
  double get _p => 1 - _t.value.clamp(0.0, 1.0);
  static const _settle = 300 / 340;
  double _settled(Curve c) => 1 - c.transform((_p / _settle).clamp(0.0, 1.0));

  double get scale => _releasing()
      ? 1 - BmsPressable.springCurve.transform(_p)
      : BmsPressable.pressCurve.transform(_t.value.clamp(0.0, 1.0));
  double get shift =>
      _releasing() ? _settled(BmsPressable.easeOutCurve) : BmsPressable.pressCurve.transform(_t.value.clamp(0.0, 1.0));
  double get tint => shift.clamp(0.0, 1.0);
  double get icon =>
      _releasing() ? _settled(BmsPressable.springCurve) : BmsPressable.pressCurve.transform(_t.value.clamp(0.0, 1.0));

  /// What [BmsIcon]s follow.
  late final Animation<double> iconPress = _IconPress(this);
}

class _IconPress extends Animation<double> with AnimationWithParentMixin<double> {
  _IconPress(this._c);
  final _Channels _c;
  @override
  Animation<double> get parent => _c._t;
  @override
  double get value => _c.style == BmsPressStyle.filter ? _c._t.value.clamp(-0.3, 1.0) : _c.icon;
}

/// Keyboard-focus outline. Standard: a 2 px ring 3 px outside the shape.
/// Filter style keeps its 3 px lime ring with a thin darker edge.
class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter({required this.visible, required this.circle, required this.radius, required this.ring})
    : edge = null,
      width = 2,
      gap = 3;

  _FocusRingPainter.legacy({
    required this.visible,
    required this.circle,
    required this.radius,
    required this.ring,
    required Color this.edge,
  }) : width = 3,
       gap = 3;

  final bool visible;
  final bool circle;
  final BorderRadius radius;
  final Color ring;
  final Color? edge;
  final double width;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible) return;
    final rect = Offset.zero & size;
    RRect shape(double grow) => circle
        ? RRect.fromRectAndRadius(rect.inflate(grow), Radius.circular(size.shortestSide / 2 + grow))
        : radius.resolve(TextDirection.ltr).toRRect(rect).inflate(grow);
    if (edge != null) {
      canvas.drawRRect(
        shape(gap + width / 2 + 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = edge!,
      );
    }
    canvas.drawRRect(
      // Ring's inner edge sits [gap] px outside the shape.
      shape(edge != null ? gap : gap + width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) =>
      old.visible != visible || old.ring != ring || old.edge != edge || old.radius != radius || old.circle != circle;
}

/// Exposes the nearest [BmsPressable]'s icon motion so [BmsIcon] can react:
/// [animation] is the press amount (1 = pressed; may dip below 0 during the
/// release overshoot), [hover] the hover amount.
class BmsPressMotion extends InheritedWidget {
  const BmsPressMotion({
    super.key,
    required this.animation,
    required super.child,
    this.hover,
    this.style = BmsPressStyle.standard,
    this.reduceMotion = false,
  });

  final Animation<double> animation;
  final Animation<double>? hover;
  final BmsPressStyle style;
  final bool reduceMotion;

  static BmsPressMotion? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<BmsPressMotion>();

  @override
  bool updateShouldNotify(BmsPressMotion old) =>
      old.animation != animation || old.hover != hover || old.style != style || old.reduceMotion != reduceMotion;
}

/// Ink-backed tappable container with the artifact's rounded shape.
/// Use instead of raw GestureDetector so press feedback + semantics are consistent.
class BmsTap extends StatelessWidget {
  const BmsTap({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 16,
    this.color,
    this.border,
    this.semanticLabel,
    this.padding,
    this.shadow,
    this.gradient,
    this.pressedScale = 0.965,
    this.inkColor,
    this.glow = false,
    this.style = BmsPressStyle.standard,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;
  final BoxBorder? border;
  final String? semanticLabel;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadow;
  final Gradient? gradient;
  final double pressedScale;

  /// Press / hover tint colour (defaults by fill brightness).
  final Color? inkColor;

  /// Lime glow for primary actions (see [BmsPressable.glow]).
  final bool glow;

  final BmsPressStyle style;

  @override
  Widget build(BuildContext context) {
    final content = padding == null ? child : Padding(padding: padding!, child: child);
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        pressedScale: pressedScale,
        inkColor: inkColor,
        glow: glow && onTap != null,
        style: style,
        decoration: BoxDecoration(color: color, gradient: gradient, border: border, boxShadow: shadow),
        child: content,
      ),
    );
  }
}
