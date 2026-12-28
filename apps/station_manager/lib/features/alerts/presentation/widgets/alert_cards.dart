import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_step_graph.dart';
import '../../domain/alert_display.dart';

/// 8-segment Station Manager progress for a work order (red when escalated).
class WoProgress extends StatelessWidget {
  const WoProgress({super.key, required this.status});
  final WorkOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final step = WorkOrderWorkflow.smStep(status);
    final fill = status == WorkOrderStatus.escalated ? t.bad : t.hRing;
    return SmStepBar(
      total: 8,
      semanticLabel: 'Step $step of 8',
      colorAt: (i) => i < step ? fill : t.surf2,
    );
  }
}

/// Open alert card with its work-order / issue panel and actions.
class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.alert,
    required this.now,
    required this.workOrder,
    required this.issue,
    required this.onTrack,
    required this.onRaise,
    required this.onView,
  });

  final Alert alert;
  final DateTime now;
  final WorkOrder? workOrder;
  final Issue? issue;

  /// Opens the work order (or the issue when only an issue exists).
  final VoidCallback onTrack;
  final VoidCallback onRaise;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final a = alert;
    final tone = alertTone(a);
    final critical = a.severity == AlertSeverity.critical && a.source == AlertSource.controller;
    final w = workOrder;
    final i = issue;
    final hasBay = a.cabinetId != null && a.bayNumber != null;
    return SmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Pulse(
                enabled: critical,
                color: t.tone(tone).$2,
                radius: 16,
                child: SmIconTile(icon: faultIcon(a.title), tone: tone, size: 52, radius: 16, iconSize: 26),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 6,
                      children: [
                        SmTag(
                          label: a.source.label,
                          tone: BmsTone.mute,
                          icon: switch (a.source) {
                            AlertSource.heartbeat => SmIcons.wifiOff,
                            AlertSource.rider => BmsIcons.user,
                            AlertSource.controller => BmsIcons.cpu,
                          },
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          background: t.surf2,
                        ),
                        Text(
                          BmsFormat.ago(a.raisedAt, now),
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    Text(
                      a.title,
                      style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            BmsIcon(BmsIcons.pin, size: 13, color: t.mute, strokeWidth: 2),
                            Flexible(
                              child: Text(
                                a.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                        if (a.source != AlertSource.rider && a.detail != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              a.detail!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (a.source == AlertSource.rider) _RiderReport(alert: a),
          if (w != null)
            _Panel(
              initials: w.assigneeName == null ? '?' : SmFormat.initials(w.assigneeName!),
              title: '${w.id} raised · ${w.assigneeName ?? 'no engineer yet'}',
              sub: woPanelSub(w),
              chip: woStatusLabel(w.status),
              tone: woTone(w.status),
<<<<<<< Updated upstream
              progress: WoProgress(status: w.status),
=======
              chipIcon: w.status == WorkOrderStatus.escalated ? BmsIcons.alert : null,
              progress: SmStepGraph(
                progress: WoProgress.of(workOrder: w, issue: i),
              ),
>>>>>>> Stashed changes
            )
          else if (i != null)
            _Panel(
              initials: SmFormat.initials(i.reportedByName),
              title: '${i.id} sent to your Service Manager',
              sub: 'Reported ${BmsFormat.ago(i.createdAt, now)}',
              chip: i.status.stationLabel,
              tone: i.status == IssueStatus.asked ? BmsTone.warn : BmsTone.info,
<<<<<<< Updated upstream
=======
              progress: SmStepGraph(progress: WoProgress.of(issue: i)),
>>>>>>> Stashed changes
            ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                flex: 3,
                child: SmPrimaryButton.compact(
                  label: w != null
                      ? 'Track WO'
                      : i != null
                      ? 'Track issue'
                      : 'Raise WO',
                  icon: BmsIcons.wo,
                  height: 44,
                  onPressed: w != null || i != null ? onTrack : onRaise,
                ),
              ),
              Expanded(
                flex: 2,
                child: SmSecondaryButton(
                  label: hasBay ? 'View details' : 'View',
                  icon: hasBay ? BmsIcons.eye : BmsIcons.pin,
                  height: 44,
                  radius: 14,
                  iconSize: 16,
                  background: t.surf,
                  onPressed: onView,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.initials,
    required this.title,
    required this.sub,
    required this.chip,
    required this.tone,
    this.chipIcon,
    this.progress,
  });

  final String initials;
  final String title;
  final String sub;
  final String chip;
  final BmsTone tone;
  final String? chipIcon;
  final Widget? progress;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              SmAvatar(initials, size: 34, accent: true, fontSize: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      title,
                      style: BmsType.body.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      sub,
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              SmTag(label: chip, tone: tone, icon: chipIcon, fontSize: 12, radius: 8),
            ],
          ),
          ?progress,
        ],
      ),
    );
  }
}

/// Read-only work-order card (tappable to the detail).
class WorkOrderCard extends StatelessWidget {
  const WorkOrderCard({super.key, required this.workOrder, required this.onTap});
  final WorkOrder workOrder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final w = workOrder;
    final tone = woTone(w.status);
    final prioColor = switch (w.priority) {
      Priority.high => t.bad,
      Priority.medium => t.warn,
      Priority.low => t.mute,
    };
    final step = WorkOrderWorkflow.smStep(w.status);
    return SmCard(
      onTap: onTap,
      semanticLabel: '${w.id}, ${w.title}, ${woStatusLabel(w.status)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              SmIconTile(icon: faultIcon(w.title), tone: tone, size: 44, radius: 14, iconSize: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 6,
                      children: [
                        SmTag(label: woStatusLabel(w.status), tone: tone),
                        Text(
                          w.id,
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        BmsIcon(BmsIcons.flag, size: 13, color: prioColor, strokeWidth: 2.2),
                        Text(
                          w.priority.label,
                          style: BmsType.caption.copyWith(color: prioColor, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    Text(
                      w.title,
                      style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      w.asset.label,
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          WoProgress(status: w.status),
          Row(
            spacing: 8,
            children: [
              SmAvatar(
                w.assigneeName == null ? '?' : SmFormat.initials(w.assigneeName!),
                size: 24,
                fontSize: 10,
              ),
              Expanded(
                child: Text(
                  woAssigneeText(w),
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                'Step $step of 8',
                style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What a rider told us: their words, the pack and who to call back.
class _RiderReport extends StatelessWidget {
  const _RiderReport({required this.alert});
  final Alert alert;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final a = alert;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          if (a.detail != null)
            Text(
              '“${a.detail}”',
              style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w500),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              if (a.packId != null) _Fact(icon: BmsIcons.battery, text: 'Pack ${a.packId}'),
              if (a.reportedBy != null) _Fact(icon: BmsIcons.user, text: a.reportedBy!),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});
  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        BmsIcon(icon, size: 13, color: t.mute, strokeWidth: 2),
        Flexible(
          child: Text(
            text,
            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
