import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/job_detail_cubit.dart';

/// Today’s jobs card (SE 01): chip + id + priority/due, title, where,
/// distance pill, View + main action.
class SeJobCard extends StatelessWidget {
  const SeJobCard({
    super.key,
    required this.workOrder,
    required this.now,
    required this.onView,
    required this.onMain,
    this.distanceKm,
    this.busy = false,
  });

  final WorkOrder workOrder;
  final DateTime now;
  final VoidCallback onView;
  final VoidCallback onMain;
  final double? distanceKm;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final isNew = wo.status == WorkOrderStatus.assigned;
    final main = switch (wo.status) {
      WorkOrderStatus.assigned || WorkOrderStatus.reopened => 'Accept',
      _ => 'Continue',
    };
    final km = wo.distanceKm != null && wo.distanceKm! > 0 ? wo.distanceKm : distanceKm;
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
              Flexible(
                child: Text(
                  '${wo.priority.label} · ${SvcFormat.due(wo, now)}',
                  style: SvcText.s(12, color: priorityColor(t, wo.priority), weight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            wo.title,
            style: SvcText.s(16, color: t.text, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(wo.asset.label, style: SvcText.s(13, color: t.mute)),
          if (wo.status == WorkOrderStatus.reopened && wo.reopenReason != null) ...[
            const SizedBox(height: 8),
            Text(
              '“${wo.reopenReason}”',
              style: SvcText.s(13, color: t.warn, weight: FontWeight.w600),
            ),
          ],
          if (km != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BmsIcon(BmsIcons.nav, size: 12, color: t.mute),
                    const SizedBox(width: 5),
                    Text(
                      '${BmsFormat.km(km)} · ${(km * 5).clamp(3, 45).round()} min',
                      style: SvcText.s(12, color: t.text, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SvcSoftButton(label: 'View', height: 42, radius: 12, fontSize: 13, onPressed: onView),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SvcSoftButton(
                  label: main,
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
      radius: 20,
      onTap: onOpen,
      semanticLabel: '$id, $title',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvcStatusChip(label: chip, tone: BmsTone.info),
              const SizedBox(width: 8),
              Text(id, style: SvcText.s(12, color: t.mute)),
              const Spacer(),
              Text(
                'From Vikram',
                style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: SvcText.s(16, color: t.text, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(where, style: SvcText.s(13, color: t.mute)),
          const SizedBox(height: 12),
          SvcSoftButton(
            label: 'Open',
            height: 42,
            radius: 12,
            fontSize: 13,
            background: t.acc,
            color: t.onAcc,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}
