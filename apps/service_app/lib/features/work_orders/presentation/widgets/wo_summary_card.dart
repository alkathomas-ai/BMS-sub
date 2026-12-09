import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';

/// WO summary card (Assign / Home rows): fault tile, chip + id, title, meta.
class WoSummaryCard extends StatelessWidget {
  const WoSummaryCard({super.key, required this.workOrder, required this.now, this.onTap, this.chip});
  final WorkOrder workOrder;
  final DateTime now;
  final VoidCallback? onTap;

  /// Overrides the leading chip (defaults to the priority).
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final tone = wo.priority == Priority.high
        ? BmsTone.bad
        : (wo.priority == Priority.medium ? BmsTone.warn : BmsTone.mute);
    return BmsCard(
      onTap: onTap,
      child: Row(
        children: [
          BmsIconTile(icon: SvcIcons.fault(wo.title), tone: tone, size: 52, radius: 16, iconSize: 26, strokeWidth: 1.8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: chip ?? SvcStatusChip(label: wo.priority.label, tone: tone, compact: true),
                    ),
                    const SizedBox(width: 8),
                    Text(wo.id, style: SvcText.s(12, color: t.mute), maxLines: 1),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  wo.title,
                  style: SvcText.s(16, color: t.text, weight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _Meta(icon: BmsIcons.pin, text: wo.asset.label, color: t.mute),
                    _Meta(
                      icon: BmsIcons.clock,
                      text: wo.status.isOpen
                          ? '${SvcFormat.dueShort(wo, now)}${wo.isOverdue(now) ? '' : ' left'}'
                          : 'Closed',
                      color: SvcFormat.dueColor(t, wo, now),
                      strong: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onTap != null) BmsIcon(BmsIcons.chevron, size: 18, color: t.mute),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, required this.color, this.strong = false});
  final String icon;
  final String text;
  final Color color;
  final bool strong;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BmsIcon(icon, size: 13, color: strong ? color : context.bms.mute),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          style: SvcText.s(12, color: color, weight: strong ? FontWeight.w600 : FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
