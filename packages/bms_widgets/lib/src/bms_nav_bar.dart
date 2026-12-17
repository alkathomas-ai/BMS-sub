import 'dart:ui';

import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_icon.dart';
import 'bms_pressable.dart';

class BmsNavItem {
  const BmsNavItem({required this.label, required this.icon, this.badge});
  final String label;
  final String icon;
  final int? badge;
}

/// Floating pill bottom navigation shared by all three apps:
/// left/right 16, bottom 24, 68 tall, 26 radius, blurred `t.bar` background.
/// The active tab expands to show its label on a lime pill.
class BmsNavBar extends StatelessWidget {
  const BmsNavBar({super.key, required this.items, required this.currentIndex, required this.onTap});

  final List<BmsNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Height to reserve at the bottom of scrollable content.
  static const double reservedHeight = 68 + 24 + 16;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x2E000000), offset: Offset(0, 20), blurRadius: 40)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: t.bar,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: t.line),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // The active tab may shrink (its label ellipsizes) on narrow
                  // screens or large text instead of overflowing the bar.
                  for (var i = 0; i < items.length; i++)
                    if (i == currentIndex)
                      Flexible(
                        child: _NavTab(item: items[i], selected: true, onTap: () => onTap(i)),
                      )
                    else
                      _NavTab(item: items[i], selected: false, onTap: () => onTap(i)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({required this.item, required this.selected, required this.onTap});
  final BmsNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = selected ? t.onAcc : t.mute;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: BmsPressable(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: BmsMotion.medium,
              curve: BmsMotion.emphasized,
              height: 48,
              constraints: const BoxConstraints(minWidth: 48),
              padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 0),
              decoration: BoxDecoration(
                color: selected ? t.acc : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      BmsIcon(item.icon, size: 21, color: fg, strokeWidth: 1.9),
                      if ((item.badge ?? 0) > 0 && !selected)
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: t.bad,
                              shape: BoxShape.circle,
                              border: Border.all(color: t.bar, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        item.label,
                        style: BmsType.meta.copyWith(color: fg),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
