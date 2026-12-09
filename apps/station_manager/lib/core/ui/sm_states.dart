import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

/// Loading placeholder list (skeleton cards).
class SmLoading extends StatelessWidget {
  const SmLoading({super.key, this.count = 3, this.height = 92});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) => BmsLoadingList(count: count, itemHeight: height);
}

/// Error card with retry.
class SmError extends StatelessWidget {
  const SmError({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => BmsErrorState(message: message, onRetry: onRetry);
}

/// Compact empty state (artifact Notifications: centred icon + "Nothing here yet").
class SmEmpty extends StatelessWidget {
  const SmEmpty({super.key, required this.message, this.icon = BmsIcons.bell});
  final String message;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        spacing: 8,
        children: [
          BmsIcon(icon, size: 26, color: t.mute, strokeWidth: 1.9),
          Text(
            message,
            textAlign: TextAlign.center,
            style: BmsType.bodySm.copyWith(color: t.mute),
          ),
        ],
      ),
    );
  }
}

/// Plain surface card used for rows and panels (radius 22 by default).
class SmCard extends StatelessWidget {
  const SmCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = 22,
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsTap(
      onTap: onTap,
      radius: radius,
      color: color ?? t.surf,
      border: borderColor == Colors.transparent ? null : Border.all(color: borderColor ?? t.line, width: borderWidth),
      padding: padding,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Hero slab (`t.hero`, `t.hLine`).
class SmHero extends StatelessWidget {
  const SmHero({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 24});
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: t.hero,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: t.hLine),
      ),
      child: child,
    );
  }
}
