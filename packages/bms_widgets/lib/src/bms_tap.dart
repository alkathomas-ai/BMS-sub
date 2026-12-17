import 'package:flutter/material.dart';

import 'bms_pressable.dart';

/// Ink-backed tappable container with the artifact's rounded shape.
/// Use instead of raw GestureDetector so ripple + semantics are consistent.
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

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    Widget content = padding == null ? child : Padding(padding: padding!, child: child);
    content = DecoratedBox(
      decoration: BoxDecoration(color: color, gradient: gradient, borderRadius: br, border: border, boxShadow: shadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onTap, borderRadius: br, child: content),
      ),
    );
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: BmsPressable(enabled: onTap != null, child: content),
    );
  }
}
