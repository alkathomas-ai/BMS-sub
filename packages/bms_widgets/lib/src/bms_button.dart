import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_icon.dart';
import 'bms_pressable.dart';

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

/// Full-width (by default) 56px button with optional leading icon and loading state.
class BmsButton extends StatelessWidget {
  const BmsButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = BmsButtonVariant.primary,
    this.loading = false,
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
  final bool expand;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final enabled = onPressed != null && !loading;
    final (bg, fg, border) = switch (variant) {
      BmsButtonVariant.primary => (t.acc, t.onAcc, null),
      BmsButtonVariant.secondary => (t.surf, t.text, Border.all(color: t.line)),
      BmsButtonVariant.danger => (t.bad, t.onBad, null),
      BmsButtonVariant.dangerSoft => (t.badBg, t.bad, null),
      BmsButtonVariant.ghost => (Colors.transparent, t.accText, null),
      BmsButtonVariant.inverse => (t.text, t.bg, null),
    };
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: fg))
        else if (icon != null)
          BmsIcon(icon!, size: 18, color: fg, strokeWidth: 2.2),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: BmsType.button.copyWith(color: fg),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailingIcon != null) ...[const SizedBox(width: 8), BmsIcon(trailingIcon!, size: 18, color: fg)],
      ],
    );
    final br = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: BmsMotion.fast,
        opacity: enabled || loading ? 1 : 0.45,
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: BmsPressable(
            enabled: enabled,
            child: DecoratedBox(
              decoration: BoxDecoration(color: bg, borderRadius: br, border: border),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: br,
                  onTap: enabled ? onPressed : null,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: child),
                ),
              ),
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
                enabled: onPressed != null,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: background ?? (filled ? t.surf : Colors.transparent),
                    borderRadius: br,
                    border: filled ? Border.all(color: t.line) : null,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: br,
                      onTap: onPressed,
                      child: Center(child: BmsIcon(icon, size: 20, color: color ?? t.text, strokeWidth: 1.9)),
                    ),
                  ),
                ),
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
