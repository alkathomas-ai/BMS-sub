import 'dart:async';
import 'dart:math' as math;

import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bms_icon.dart';
import 'bms_icons.dart';
import 'bms_tap.dart';

enum BmsButtonVariant {
  /// Lime fill, dark label — primary CTA.
  primary,

  /// Surface fill with hairline border.
  secondary,

  /// Destructive (bad tone fill).
  danger,

  /// Danger outline / tinted (e.g. "Not fixed").
  dangerSoft,

  /// Text-only.
  ghost,

  /// Solid inverse (text colour fill) — used on light hero cards.
  inverse,
}

/// Full-width (by default) 56px button with optional leading icon and
/// loading / success / error states.
///
/// State changes are animated: the leading icon, spinner, check and error
/// mark swap with a scale + fade (the success check pops in), the label
/// cross-fades, and the fill and text colours blend into the new state.
/// Press / hover / focus feedback comes from [BmsPressable]; primary buttons
/// add the soft lime glow and a light haptic on press.
///
/// Taps are ignored while [loading], [success] or [error] is showing, and a
/// second tap within [BmsButton.repeatGuard] of the first is dropped, so a
/// double tap cannot start an action twice.
class BmsButton extends StatefulWidget {
  const BmsButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = BmsButtonVariant.primary,
    this.loading = false,
    this.success = false,
    this.error = false,
    this.expand = true,
    this.height = BmsSize.button,
    this.radius = BmsRadius.xl,
    this.trailingIcon,
  });

  const BmsButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.success = false,
    this.error = false,
    this.expand = true,
    this.height = BmsSize.button,
    this.radius = BmsRadius.xl,
    this.trailingIcon,
  }) : variant = BmsButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final String? trailingIcon;
  final BmsButtonVariant variant;
  final bool loading;

  /// Brief confirmation state (check icon, not tappable) shown after an
  /// action succeeds, before the screen moves on.
  final bool success;

  /// Brief failure state (alert mark, `bad` tone, not tappable).
  final bool error;
  final bool expand;
  final double height;
  final double radius;

  /// Window in which a repeated tap is treated as a double tap and ignored.
  static const repeatGuard = Duration(milliseconds: 400);

  /// Duration of the state (colour / icon / label) transitions.
  static const stateDuration = Duration(milliseconds: 220);

  @override
  State<BmsButton> createState() => _BmsButtonState();
}

class _BmsButtonState extends State<BmsButton> {
  Timer? _guard; // running while a repeat tap would count as a double tap

  @override
  void dispose() {
    _guard?.cancel();
    super.dispose();
  }

  void _tap() {
    if (_guard?.isActive ?? false) return;
    _guard = Timer(BmsButton.repeatGuard, () {});
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final w = widget;
    final busy = w.loading || w.success || w.error;
    final enabled = w.onPressed != null && !busy;
    final (bg, fg, border) = w.error
        ? (t.bad, t.onBad, null)
        : switch (w.variant) {
            BmsButtonVariant.primary => (t.acc, t.onAcc, null),
            BmsButtonVariant.secondary => (t.surf, t.text, Border.all(color: t.line)),
            BmsButtonVariant.danger => (t.bad, t.onBad, null),
            BmsButtonVariant.dangerSoft => (t.badBg, t.bad, null),
            BmsButtonVariant.ghost => (Colors.transparent, t.accText, null),
            BmsButtonVariant.inverse => (t.text, t.bg, null),
          };
    final br = BorderRadius.circular(w.radius);
    final primary = w.variant == BmsButtonVariant.primary;
    final labelWeight = Theme.of(context).textTheme.labelLarge?.fontWeight;

    return Semantics(
      button: true,
      enabled: enabled,
      liveRegion: w.success || w.error,
      label: w.label,
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: BmsMotion.fast,
        opacity: enabled || busy ? 1 : 0.45,
        child: SizedBox(
          height: w.height,
          width: w.expand ? double.infinity : null,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: bg),
            duration: BmsButton.stateDuration,
            curve: Curves.easeOut,
            builder: (context, fill, _) => TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: fg),
              duration: BmsButton.stateDuration,
              curve: Curves.easeOut,
              builder: (context, ink, _) {
                final color = ink ?? fg;
                // Leading slot: icon → spinner → check / alert, each scaling in.
                final String? glyph = w.success
                    ? BmsIcons.check
                    : w.error
                    ? BmsIcons.alert
                    : w.loading
                    ? null
                    : w.icon;
                final Widget? lead = w.loading
                    ? SizedBox.square(
                        key: const ValueKey('spinner'),
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: color),
                      )
                    : glyph == null
                    ? null
                    : BmsIcon(
                        key: ValueKey(glyph),
                        glyph,
                        size: 18,
                        color: color,
                        strokeWidth: w.success ? 2.6 : 2.2,
                      );
                final content = Row(
                  mainAxisSize: w.expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSize(
                      duration: BmsButton.stateDuration,
                      curve: Curves.easeOutCubic,
                      child: lead == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: AnimatedSwitcher(
                                duration: BmsButton.stateDuration,
                                switchInCurve: w.success ? Curves.easeOutBack : Curves.easeOut,
                                switchOutCurve: Curves.easeIn,
                                transitionBuilder: (child, a) => FadeTransition(
                                  opacity: a,
                                  child: ScaleTransition(scale: Tween(begin: 0.4, end: 1.0).animate(a), child: child),
                                ),
                                child: lead,
                              ),
                            ),
                    ),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: BmsButton.stateDuration,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(a),
                            child: child,
                          ),
                        ),
                        layoutBuilder: (current, previous) =>
                            Stack(alignment: Alignment.center, children: [...previous, ?current]),
                        child: Text(
                          w.label,
                          key: ValueKey(w.label),
                          // Apps may make button labels heavier via textTheme.labelLarge.
                          style: BmsType.button.copyWith(color: color, fontWeight: labelWeight),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    if (w.trailingIcon != null) ...[
                      const SizedBox(width: 8),
                      BmsIcon(w.trailingIcon!, size: 18, color: color),
                    ],
                  ],
                );
                return BmsPressable(
                  borderRadius: br,
                  // Primary keeps its lime glow while loading / succeeding;
                  // secondary stays flat. No glow on the red error state.
                  glow: primary && !w.error && (enabled || busy),
                  decoration: BoxDecoration(color: fill ?? bg, border: border),
                  disabledCursor: true,
                  onTap: enabled ? _tap : null,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: content),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// 44×44 square icon button (header actions, back button).
class BmsIconButton extends StatelessWidget {
  const BmsIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.badge,
    this.size = BmsSize.minTouch,
    this.radius = 14,
    this.filled = true,
    this.color,
    this.background,
  });

  final String icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  /// Optional count badge (lime pill, top-right).
  final int? badge;
  final double size;
  final double radius;
  final bool filled;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final br = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      label: badge != null && badge! > 0 ? '$semanticLabel, $badge unread' : semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: BmsPressable(
                borderRadius: br,
                disabledCursor: true,
                decoration: BoxDecoration(
                  color: background ?? (filled ? t.surf : Colors.transparent),
                  border: filled ? Border.all(color: t.line) : null,
                ),
                onTap: onPressed,
                child: Center(child: BmsIcon(icon, size: 20, color: color ?? t.text, strokeWidth: 1.9)),
              ),
            ),
            if (badge != null && badge! > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: t.acc,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: t.bg, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$badge',
                    style: BmsType.overline.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0, color: t.onAcc),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A [BmsButton] that runs an async action and shows what happened:
///
/// 1. tap — the press feedback plays; further taps are ignored;
/// 2. a spinner while [onPressed] runs;
/// 3. **success** (it returned true): the check pops in with [successLabel],
///    held for [successHold], and only then [onSuccess] runs (close a sheet,
///    navigate);
/// 4. **failure** (it returned false or threw): the button turns the `bad`
///    tone with an alert mark and [failureLabel], gives a short shake, then
///    after [failureHold] returns to normal so the user can retry.
///    [onFailure] gets the error (null when the action returned false — it
///    has usually shown its own message).
class BmsActionButton extends StatefulWidget {
  const BmsActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.onSuccess,
    this.onFailure,
    this.successLabel = 'Done',
    this.failureLabel = 'Try again',
    this.icon,
    this.trailingIcon,
    this.variant = BmsButtonVariant.primary,
    this.height = BmsSize.button,
    this.radius = BmsRadius.xl,
    this.expand = true,
    this.successHold = const Duration(milliseconds: 650),
    this.failureHold = const Duration(milliseconds: 1400),
  });

  final String label;
  final Future<bool> Function()? onPressed;
  final VoidCallback? onSuccess;
  final void Function(Object? error)? onFailure;
  final String successLabel;
  final String failureLabel;
  final String? icon;
  final String? trailingIcon;
  final BmsButtonVariant variant;
  final double height;
  final double radius;
  final bool expand;

  /// How long the success state stays up before [onSuccess] runs.
  final Duration successHold;

  /// How long the failure state stays up before the button resets.
  final Duration failureHold;

  @override
  State<BmsActionButton> createState() => _BmsActionButtonState();
}

enum _ActionPhase { idle, busy, done, failed }

class _BmsActionButtonState extends State<BmsActionButton> with SingleTickerProviderStateMixin {
  _ActionPhase _phase = _ActionPhase.idle;
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_phase != _ActionPhase.idle) return; // already processing
    setState(() => _phase = _ActionPhase.busy);
    Object? error;
    var ok = false;
    try {
      ok = await widget.onPressed!();
    } catch (e) {
      error = e;
    }
    if (!mounted) return;
    if (ok) {
      setState(() => _phase = _ActionPhase.done);
      unawaited(HapticFeedback.lightImpact());
      await Future<void>.delayed(widget.successHold);
      if (mounted) widget.onSuccess?.call();
      return;
    }
    setState(() => _phase = _ActionPhase.failed);
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_shake.forward(from: 0));
    widget.onFailure?.call(error);
    await Future<void>.delayed(widget.failureHold);
    if (mounted) setState(() => _phase = _ActionPhase.idle);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) {
      // Damped side-to-side shake: three swings, settling to rest.
      final v = _shake.value;
      final dx = v == 0 || v == 1 ? 0.0 : math.sin(v * math.pi * 6) * 6 * (1 - v);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
    child: BmsButton(
      label: switch (_phase) {
        _ActionPhase.done => widget.successLabel,
        _ActionPhase.failed => widget.failureLabel,
        _ => widget.label,
      },
      icon: widget.icon,
      trailingIcon: _phase == _ActionPhase.idle ? widget.trailingIcon : null,
      variant: widget.variant,
      height: widget.height,
      radius: widget.radius,
      expand: widget.expand,
      loading: _phase == _ActionPhase.busy,
      success: _phase == _ActionPhase.done,
      error: _phase == _ActionPhase.failed,
      onPressed: widget.onPressed == null ? null : _run,
    ),
  );
}
