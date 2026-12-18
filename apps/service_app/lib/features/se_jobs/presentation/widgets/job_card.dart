import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../se_home/presentation/se_icons.dart';
import '../cubit/job_detail_cubit.dart';

/// Engineer-facing tag for a job in the Works list: (label, tone).
(String, BmsTone) seWorkTag(WorkOrder wo) => switch (wo.status) {
  WorkOrderStatus.assigned || WorkOrderStatus.reopened => ('New', BmsTone.bad),
  WorkOrderStatus.accepted => ('To do', BmsTone.mute),
  WorkOrderStatus.enRoute || WorkOrderStatus.onSite || WorkOrderStatus.repairing => ('In progress', BmsTone.ok),
  WorkOrderStatus.onHold || WorkOrderStatus.resolved || WorkOrderStatus.escalated => ('Waiting', BmsTone.warn),
  _ => ('Done', BmsTone.ok),
};

/// Works list card (SEWorks v2): icon tile, title, `id · where`, tag, 5-step
/// bar and a right-aligned time note.
class SeWorkCard extends StatelessWidget {
  const SeWorkCard({super.key, required this.workOrder, required this.when, required this.onTap});

  final WorkOrder workOrder;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final (tag, tone) = seWorkTag(wo);
    final step = seStepOf(wo.status);
    final inProgress = tag == 'In progress';
    return BmsCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      semanticLabel: '${wo.id}, ${wo.title}, $tag',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BmsIconTile(
                icon: SvcIcons.fault(wo.title),
                size: 44,
                radius: 14,
                iconSize: 20,
                background: t.surf2,
                foreground: t.text,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wo.title, style: SvcText.strong(15, t.text), overflow: TextOverflow.ellipsis),
                    Text(
                      '${wo.id} · ${wo.asset.label}',
                      style: SvcText.s(12, color: t.mute),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SvcStatusChip(label: tag, tone: tone),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < 5; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: i < step ? t.accText : (i == step && inProgress ? t.mute : t.surf2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  when,
                  style: SvcText.strong(12, t.mute),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Today’s jobs card (SEHome v2): status chip + id + priority/due, icon tile
/// with title and where, distance pill, then Decline / Accept (new jobs) or an
/// Open job action.
class SeJobCard extends StatelessWidget {
  const SeJobCard({
    super.key,
    required this.workOrder,
    required this.now,
    required this.onView,
    required this.onMain,
    this.onDecline,
    this.distanceKm,
    this.busy = false,
  });

  final WorkOrder workOrder;
  final DateTime now;
  final VoidCallback onView;
  final VoidCallback onMain;
  final VoidCallback? onDecline;
  final double? distanceKm;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final isNew = wo.status == WorkOrderStatus.assigned || wo.status == WorkOrderStatus.reopened;
    final km = wo.distanceKm != null && wo.distanceKm! > 0 ? wo.distanceKm : distanceKm;
    final pc = priorityColor(t, wo.priority);
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isNew ? t.accText : t.line, width: isNew ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvcStatusChip(label: seLabel(wo.status), tone: isNew ? BmsTone.bad : statusTone(wo.status)),
              const SizedBox(width: 8),
              Text(wo.id, style: SvcText.s(12, color: t.mute)),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: pc, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  '${wo.priority.label} · ${SvcFormat.dueShort(wo, now)}',
                  style: SvcText.s(12, color: pc, weight: FontWeight.w700),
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
                size: 42,
                radius: 14,
                iconSize: 20,
                background: seSoft(t),
                foreground: t.text,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wo.title, style: SvcText.strong(16, t.text), overflow: TextOverflow.ellipsis),
                    Text(
                      wo.asset.label,
                      style: SvcText.s(13, color: t.mute),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (km != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BmsIcon(BmsIcons.nav, size: 12, color: t.text, strokeWidth: 2.4),
                      const SizedBox(width: 5),
                      Text(BmsFormat.km(km), style: SvcText.strong(12, t.text)),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (wo.status == WorkOrderStatus.reopened && wo.reopenReason != null) ...[
            const SizedBox(height: 8),
            Text(
              '“${wo.reopenReason}”',
              style: SvcText.s(13, color: t.warn, weight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 12),
          if (isNew)
            Row(
              children: [
                Expanded(
                  child: SvcSoftButton(
                    label: 'Decline',
                    height: 44,
                    radius: 12,
                    background: t.surf,
                    color: t.bad,
                    bordered: true,
                    onPressed: busy ? null : onDecline,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SvcSoftButton(
                    label: 'Accept',
                    icon: BmsIcons.check,
                    iconColor: t.onAcc,
                    height: 44,
                    radius: 12,
                    background: t.acc,
                    color: t.onAcc,
                    onPressed: busy ? null : onMain,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: SvcSoftButton(label: 'View', height: 42, radius: 12, fontSize: 13, onPressed: onView),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SvcSoftButton(
                    label: 'Open job',
                    height: 42,
                    radius: 12,
                    fontSize: 13,
                    background: t.acc,
                    color: t.onAcc,
                    onPressed: busy ? null : onMain,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
    return Semantics(container: true, label: '${wo.id}, ${seLabel(wo.status)}', child: card);
  }
}

/// Onboarding job card (Site visit SV-0412 / Installation IN-0412).
class SeOnboardingJobCard extends StatelessWidget {
  const SeOnboardingJobCard({
    super.key,
    required this.id,
    required this.title,
    required this.where,
    required this.chip,
    required this.onOpen,
  });

  final String id;
  final String title;
  final String where;
  final String chip;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onOpen,
      semanticLabel: '$id, $title',
      child: Row(
        children: [
          BmsIconTile(
            icon: SeIcons.pinDrop,
            size: 44,
            radius: 14,
            iconSize: 20,
            background: t.surf2,
            foreground: t.text,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SvcText.strong(15, t.text), overflow: TextOverflow.ellipsis),
                Text(
                  '$id · $where',
                  style: SvcText.s(12, color: t.mute),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SvcStatusChip(label: chip, tone: BmsTone.info),
        ],
      ),
    );
  }
}
