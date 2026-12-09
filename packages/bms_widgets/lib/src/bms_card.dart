import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_tap.dart';

/// Surface card: `t.surf`, 1px `t.line` border, 22px radius by default.
class BmsCard extends StatelessWidget {
  const BmsCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = BmsRadius.xxl,
    this.color,
    this.borderColor,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsTap(
      onTap: onTap,
      radius: radius,
      color: color ?? t.surf,
      border: Border.all(color: borderColor ?? t.line),
      padding: padding,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Hero slab (dark slab in dark theme / white card in light) used for
/// headline metrics.
class BmsHeroCard extends StatelessWidget {
  const BmsHeroCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsTap(
      onTap: onTap,
      radius: BmsRadius.hero,
      color: t.hero,
      border: Border.all(color: t.hLine),
      padding: padding,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: t.hText),
        child: child,
      ),
    );
  }
}
