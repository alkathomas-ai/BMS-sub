import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';

/// SM 02 list card: status chip + id + priority, title, where, optional hold
/// banner, footer with engineer and due text.
class WoListCard extends StatelessWidget {
  const WoListCard({super.key, required this.workOrder, required this.now, this.onTap});
  final WorkOrder workOrder;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final (due, dueColor) = SvcFormat.listFooter(t, wo, now);
    return BmsCard(
      radius: 20,
      onTap: onTap,
      semanticLabel: '${wo.id}, ${wo.status.label}, ${wo.title}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(child: WoStatusChip(status: wo.status)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  wo.id,
                  style: SvcText.s(12, color: t.mute),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              PriorityInline(priority: wo.priority),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            wo.title,
            style: SvcText.s(16, color: t.text, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(wo.asset.label, style: SvcText.s(13, color: t.mute)),
          if (wo.status == WorkOrderStatus.onHold && wo.holdReason != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: t.warnBg, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  BmsIcon(BmsIcons.alert, size: 15, color: t.warn),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: wo.holdReason, style: SvcText.strong(13, t.text)),
                          if (wo.holdFinding != null) TextSpan(text: ' · “${wo.holdFinding}”'),
                        ],
                      ),
                      style: SvcText.s(13, color: t.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: Row(
              children: [
                SvcAvatar(
                  initials: wo.assigneeName == null ? '—' : SvcFormat.initials(wo.assigneeName!),
                  size: 26,
                  fontSize: 10,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    wo.assigneeName ?? 'Unassigned',
                    style: SvcText.s(12, color: t.text, weight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    due,
                    style: SvcText.s(12, color: dueColor, weight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
