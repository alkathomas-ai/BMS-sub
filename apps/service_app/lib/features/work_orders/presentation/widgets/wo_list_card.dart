import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';

/// SM Orders (v2) board card: priority stripe, status chip + id + priority/due,
/// fault tile with title and where, 5-step stage bar, owner pill + stage text.
class WoListCard extends StatelessWidget {
  const WoListCard({super.key, required this.workOrder, required this.now, this.onTap});
  final WorkOrder workOrder;
  final DateTime now;
  final VoidCallback? onTap;

  static const stages = ['New', 'Assigned', 'Repairing', 'Verify', 'Closed'];

  /// 0..4 position on the New → Assigned → Repairing → Verify → Closed bar.
  static int stageIndex(WorkOrderStatus s) => switch (s) {
    WorkOrderStatus.unassigned => 0,
    WorkOrderStatus.assigned ||
    WorkOrderStatus.accepted ||
    WorkOrderStatus.enRoute ||
    WorkOrderStatus.onSite ||
    WorkOrderStatus.reopened => 1,
    WorkOrderStatus.repairing || WorkOrderStatus.onHold || WorkOrderStatus.escalated => 2,
    WorkOrderStatus.resolved => 3,
    WorkOrderStatus.closed || WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => 4,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final (due, dueColor) = SvcFormat.listFooter(t, wo, now);
    final pc = priorityColor(t, wo.priority);
    final high = wo.priority == Priority.high;
    final stage = stageIndex(wo.status);
    final closed = stage == 4;

    // Owner pill: who has the ball.
    final String own;
    final Color ownBg;
    final Color ownFg;
    final Color ownDot;
    final Color ownInk;
    final String ini;
    if (closed) {
      own = 'Closed by you';
      ownBg = t.surf2;
      ownFg = t.mute;
      ownDot = t.accText;
      ownInk = const Color(0xFF0A0C0F);
      ini = wo.assigneeName == null ? 'SM' : SvcFormat.initials(wo.assigneeName!);
    } else if (wo.status == WorkOrderStatus.escalated || wo.status == WorkOrderStatus.onHold) {
      own = 'With Super Admin';
      ownBg = t.warnBg;
      ownFg = t.warn;
      ownDot = t.warn;
      ownInk = t.bg;
      ini = 'SA';
    } else if (wo.status == WorkOrderStatus.unassigned || wo.status == WorkOrderStatus.resolved) {
      own = 'You decide';
      ownBg = t.chip;
      ownFg = t.accText;
      ownDot = t.acc;
      ownInk = t.onAcc;
      ini = 'SM';
    } else {
      own = 'With ${wo.assigneeName ?? 'engineer'}';
      ownBg = t.infoBg;
      ownFg = t.info;
      ownDot = t.info;
      ownInk = t.bg;
      ini = wo.assigneeName == null ? '—' : SvcFormat.initials(wo.assigneeName!);
    }
    final reported = closed ? '' : ' · reported ${SvcFormat.hm(now.difference(wo.createdAt))} ago';
    final stageColor = ownDot;

    return BmsCard(
      radius: 22,
      onTap: onTap,
      padding: EdgeInsets.zero,
      semanticLabel: '${wo.id}, ${wo.status.label}, ${wo.title}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 14,
              bottom: 14,
              width: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: pc,
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: WoStatusChip(status: wo.status, compact: true)),
                      const SizedBox(width: 8),
                      Text(wo.id, style: SvcText.s(12, color: t.mute), maxLines: 1),
                      const Spacer(),
                      SvcSwatch(color: pc),
                      const SizedBox(width: 5),
                      Text(
                        wo.priority.label,
                        style: SvcText.s(12, color: pc, weight: FontWeight.w700),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '· $due',
                          style: SvcText.s(12, color: dueColor, weight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      BmsIconTile(
                        icon: SvcIcons.fault(wo.title),
                        size: 40,
                        radius: 13,
                        iconSize: 20,
                        background: high ? t.badBg : t.surf2,
                        foreground: high ? t.bad : t.text,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wo.title,
                              style: SvcText.s(15, color: t.text, weight: FontWeight.w700),
                            ),
                            Text('${wo.asset.label}$reported', style: SvcText.s(12, color: t.mute)),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                  Semantics(
                    label: 'Step ${stage + 1} of 5: ${stages[stage]}',
                    child: Row(
                      children: [
                        for (var i = 0; i < 5; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: i < stage ? t.accText : (i == stage ? stageColor : t.surf2),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(4, 4, 9, 4),
                          decoration: BoxDecoration(color: ownBg, borderRadius: BorderRadius.circular(999)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(color: ownDot, shape: BoxShape.circle),
                                alignment: Alignment.center,
                                child: Text(
                                  ini,
                                  style: SvcText.s(9, color: ownInk, weight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  own,
                                  style: SvcText.s(12, color: ownFg, weight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(stages[stage], style: SvcText.s(12, color: t.mute)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
