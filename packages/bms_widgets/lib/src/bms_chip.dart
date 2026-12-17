import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_icon.dart';
import 'bms_pressable.dart';

/// Status pill: tone background, tone foreground, 11px/700 label.
class BmsStatusChip extends StatelessWidget {
  const BmsStatusChip({
    super.key,
    required this.label,
    this.tone = BmsTone.mute,
    this.icon,
    this.dot = false,
    this.radius = 9,
  });

  final String label;
  final BmsTone tone;
  final String? icon;
  final bool dot;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = context.bms.tone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[BmsIcon(icon!, size: 12, color: fg, strokeWidth: 2.4), const SizedBox(width: 4)],
          Text(label, style: BmsType.overline.copyWith(letterSpacing: 0, color: fg), maxLines: 1),
        ],
      ),
    );
  }
}

/// Selectable filter chip (lists: "All · Open · Assigned …").
class BmsFilterChip extends StatelessWidget {
  const BmsFilterChip({super.key, required this.label, required this.selected, this.onTap, this.count});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = selected ? t.hSelText : t.mute;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? t.hSel : t.surf,
        shape: StadiumBorder(side: BorderSide(color: selected ? Colors.transparent : t.line)),
        child: BmsPressable(
          enabled: onTap != null,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: selected ? t.hSelShadow : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: BmsType.meta.copyWith(color: fg)),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: BmsType.meta.copyWith(color: selected ? t.accText : t.mute, fontWeight: FontWeight.w800),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded square tile holding an icon in a tone colour.
class BmsIconTile extends StatelessWidget {
  const BmsIconTile({
    super.key,
    required this.icon,
    this.tone = BmsTone.ok,
    this.size = 40,
    this.iconSize,
    this.radius,
    this.background,
    this.foreground,
    this.strokeWidth = 2,
  });

  final String icon;
  final BmsTone tone;
  final double size;
  final double? iconSize;
  final double? radius;
  final Color? background;
  final Color? foreground;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = context.bms.tone(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background ?? bg, borderRadius: BorderRadius.circular(radius ?? size * 0.325)),
      alignment: Alignment.center,
      child: BmsIcon(icon, size: iconSize ?? size * 0.5, color: foreground ?? fg, strokeWidth: strokeWidth),
    );
  }
}

/// Circular initials avatar (lime by default).
class BmsAvatar extends StatelessWidget {
  const BmsAvatar({super.key, required this.initials, this.size = 44, this.background, this.foreground});
  final String initials;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background ?? t.acc, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: BmsType.button.copyWith(color: foreground ?? t.onAcc, fontSize: size * 0.34),
      ),
    );
  }
}
