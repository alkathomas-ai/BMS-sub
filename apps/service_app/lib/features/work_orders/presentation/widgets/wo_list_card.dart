import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../se_home/presentation/se_icons.dart';

/// SM 02 board card (compact): status chip + id + priority/due, fault tile
/// with title and where, labelled 5-step bar, owner + current step (and a lime
/// Assign Engineer button on unassigned orders).
class WoListCard extends StatelessWidget {
  const WoListCard({super.key, required this.workOrder, required this.now, this.onTap, this.onAssign});
  final WorkOrder workOrder;
  final DateTime now;
  final VoidCallback? onTap;

  /// Shown as a lime "Assign Engineer" button on unassigned orders.
  final VoidCallback? onAssign;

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
    final attn = wo.status == WorkOrderStatus.unassigned;
    final lime = t.isDark ? const Color(0xFFC8F560) : const Color(0xFF8CC43A);

    // Status chip colours (SM 02 palette).
    final (chipBg, chipFg) = switch (wo.status) {
      WorkOrderStatus.unassigned => (t.badBg, t.bad),
      WorkOrderStatus.resolved => (t.chip, t.accText),
      WorkOrderStatus.closed || WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => (t.surf2, t.mute),
      WorkOrderStatus.repairing || WorkOrderStatus.onHold || WorkOrderStatus.escalated => (t.warnBg, t.warn),
      _ => (t.infoBg, t.info),
    };
    final chipLabel = wo.status == WorkOrderStatus.resolved ? 'To verify' : wo.status.label;

    // Who has the ball.
    final String own;
    final Color ownFg;
    final Color ownDot;
    final Color ownInk;
    final String ini;
    if (closed) {
      own = 'Closed by you';
      ownFg = t.mute;
      ownDot = t.accText;
      ownInk = const Color(0xFF0A0C0F);
      ini = wo.assigneeName == null ? 'SM' : SvcFormat.initials(wo.assigneeName!);
    } else if (wo.status == WorkOrderStatus.escalated || wo.status == WorkOrderStatus.onHold) {
      own = 'With Super Admin';
      ownFg = t.warn;
      ownDot = t.warn;
      ownInk = t.isDark ? const Color(0xFF0A0C0F) : Colors.white;
      ini = 'SA';
    } else if (attn || wo.status == WorkOrderStatus.resolved) {
      own = 'You decide';
      ownFg = t.accText;
      ownDot = const Color(0xFFC8F560);
      ownInk = const Color(0xFF0A0C0F);
      ini = 'SM';
    } else {
      own = 'With ${wo.assigneeName ?? 'engineer'}';
      ownFg = t.info;
      ownDot = t.info;
      ownInk = t.isDark ? const Color(0xFF0A0C0F) : Colors.white;
      ini = wo.assigneeName == null ? '—' : SvcFormat.initials(wo.assigneeName!);
    }
    final reported = closed ? '' : ' · reported ${SvcFormat.hm(now.difference(wo.createdAt))} ago';
    final tint = t.isDark ? const Color(0xFF171D12) : const Color(0xFFF4F9E8);
    final tintBd = t.isDark ? const Color(0x61C8F560) : const Color(0x6B6EA014);

    return Semantics(
      label: '${wo.id}, ${wo.status.label}, ${wo.title}',
      button: true,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        pressedScale: 0.98,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(
          color: attn ? tint : t.surf,
          border: Border.all(color: attn ? tintBd : t.line),
          boxShadow: [
            attn
                ? const BoxShadow(color: Color(0x246EA014), offset: Offset(0, 8), blurRadius: 22)
                : const BoxShadow(color: Color(0x0A0A0C0F), offset: Offset(0, 1), blurRadius: 2),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(7)),
                    child: Text(
                      chipLabel,
                      style: SvcText.s(10.5, color: chipFg, weight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    wo.id,
                    style: SvcText.s(11, color: t.mute, weight: FontWeight.w600),
                    maxLines: 1,
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: attn
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 4,
                                children: [
                                  BmsIcon(BmsIcons.alert, size: 12, color: t.warn, strokeWidth: 2.4),
                                  Text(
                                    'Unassigned · Priority Attention',
                                    maxLines: 1,
                                    style: SvcText.s(10, color: t.warn, weight: FontWeight.w700),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 5,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(color: pc, borderRadius: BorderRadius.circular(2)),
                                  ),
                                  Text(
                                    wo.priority.label,
                                    style: SvcText.s(11, color: t.text, weight: FontWeight.w700),
                                  ),
                                  // Text(
                                  //   '· $due',
                                  //   maxLines: 1,
                                  //   style: SvcText.s(11, color: dueColor, weight: FontWeight.w600),
                                  // ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 10,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: high ? t.badBg : seSoft(t),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.line),
                    ),
                    child: Center(
                      child: BmsIcon(
                        SvcIcons.fault(wo.title),
                        size: 19,
                        color: high ? t.bad : t.text,
                        strokeWidth: 1.9,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wo.title,
                          style: SvcText.s(16, color: t.text, weight: FontWeight.w800, height: 1.25),
                        ),
                        Text('${wo.asset.label}$reported', style: SvcText.s(11.5, color: t.mute)),
                      ],
                    ),
                  ),
                ],
              ),
              Semantics(
                label: 'Progress: step ${stage + 1} of 5, ${stages[stage]}',
                child: Row(
                  spacing: 3,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            spacing: 5,
                            children: [
                              Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i <= stage ? lime : t.surf2,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              Text(
                                stages[i],
                                maxLines: 1,
                                style: SvcText.s(
                                  10,
                                  color: i == stage ? t.text : t.mute,
                                  weight: i == stage ? FontWeight.w800 : FontWeight.w600,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 26),
                child: Row(
                  spacing: 6,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(color: ownDot, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(
                        ini,
                        style: SvcText.s(8, color: ownInk, weight: FontWeight.w800),
                      ),
                    ),
                    Flexible(
                      flex: 3,
                      child: Text(
                        own,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SvcText.s(11, color: ownFg, weight: FontWeight.w700),
                      ),
                    ),
                    // Container(width: 1, height: 12, color: t.mute.withValues(alpha: 0.4)),
                    // Expanded(
                    // flex: 4,
                    // child: Text.rich(
                    // TextSpan(
                    //   children: [
                    //     const TextSpan(text: 'Current Step: '),
                    //     TextSpan(
                    //       text: stages[stage],
                    //       style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                    //     ),
                    //   ],
                    // ),
                    // maxLines: 1,
                    // overflow: TextOverflow.ellipsis,
                    // style: SvcText.s(11, color: t.mute),
                    // ),
                    // ),
                    if (attn && onAssign != null)
                      BmsPressable(
                        onTap: onAssign,
                        borderRadius: BorderRadius.circular(8),
                        decoration: const BoxDecoration(color: Color(0xFFC8F560)),
                        child: Container(
                          height: 26,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.center,
                          child: Text(
                            'Assign Engineer',
                            maxLines: 1,
                            style: SvcText.s(11, color: const Color(0xFF0A0C0F), weight: FontWeight.w800),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
