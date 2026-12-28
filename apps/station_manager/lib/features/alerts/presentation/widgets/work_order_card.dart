import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_step_graph.dart';
import '../../../../core/ui/sm_timeline.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/alert_display.dart';
import '../../domain/wo_display.dart';

/// Read-only work-order card on the Work orders tab. "Show details" expands
/// it in place: your report, a facts grid, the event timeline and a link to
/// the full work order.
class WorkOrderCard extends StatefulWidget {
  const WorkOrderCard({
    super.key,
    required this.workOrder,
    required this.issue,
    required this.people,
    required this.now,
    required this.onOpen,
    this.onMessage,
  });

  final WorkOrder workOrder;

  /// The Station Manager's original report, when the work order came from one.
  final Issue? issue;
  final WoPeople people;
  final DateTime now;
  final VoidCallback onOpen;

  /// Opens the work order's conversation with the engineer. Null hides the
  /// Message button.
  final VoidCallback? onMessage;

  @override
  State<WorkOrderCard> createState() => _WorkOrderCardState();
}

class _WorkOrderCardState extends State<WorkOrderCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final w = widget.workOrder;
    final tone = woTone(w.status);
    final prioColor = switch (w.priority) {
      Priority.high => sm.fault,
      Priority.medium => sm.reserved,
      Priority.low => t.mute,
    };
    final progress = WoProgress.of(workOrder: w, issue: widget.issue);
    return SmCard(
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
                        Expanded(
                          child: Text(
                            w.id,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w600),
                          ),
                        ),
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
          SmStepGraph(progress: progress),
          Row(
            spacing: 8,
            children: [
              SmAvatar(
                w.assigneeName == null ? '?' : SmRoles.initials(w.assigneeName!),
                size: 30,
                fontSize: 11,
              ),
              Expanded(
                child: Text(
                  woAssigneeText(w),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              if (w.assigneeName != null && widget.onMessage != null)
                BmsTap(
                  onTap: widget.onMessage,
                  radius: 12,
                  color: t.surf,
                  border: Border.all(color: t.line2),
                  semanticLabel: 'Message ${w.assigneeName}',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        BmsIcon(SmIcons.chat, size: 15, color: t.text, strokeWidth: 2),
                        Text(
                          'Message',
                          style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  progress.cancelled
                      ? 'Cancelled'
                      : progress.done
                      ? 'Done'
                      : progress.step!.label,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
            ],
          ),
          Semantics(
            button: true,
            expanded: _open,
            label: _open ? 'Hide details' : 'Show details',
            excludeSemantics: true,
            child: BmsTap(
              onTap: () => setState(() => _open = !_open),
              radius: 12,
              color: t.surf,
              border: Border.all(color: t.line2),
              child: SizedBox(
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      _open ? 'Hide details' : 'Show details',
                      style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: BmsMotion.fast,
                      child: BmsIcon(SmIcons.chevronDown, size: 14, color: t.text, strokeWidth: 2.2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            _Details(workOrder: w, issue: widget.issue, people: widget.people, now: widget.now, onOpen: widget.onOpen),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.workOrder,
    required this.issue,
    required this.people,
    required this.now,
    required this.onOpen,
  });

  final WorkOrder workOrder;
  final Issue? issue;
  final WoPeople people;
  final DateTime now;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final w = workOrder;
    final i = issue;
    final r = w.resolution;
    final note = (i?.note.trim().isNotEmpty ?? false) ? '“${i!.note.trim()}”' : (w.description ?? 'No note');
    final photos = i?.photos.length ?? 0;
    final report = [note, if (i != null) photos == 1 ? '1 photo' : '$photos photos'].join(' · ');
    final fix = fixMinutes(w);
    final facts = [
      ('Engineer', w.assigneeName ?? 'Not assigned yet'),
      if (fix != null) ('Fixed in', fixTimeLabel(fix)) else ('Due', w.status.isOpen ? dueText(w, now) : '—'),
      ('Root cause', r?.rootCause ?? w.holdFinding ?? 'Not found yet'),
      (
        'Parts used',
        r != null
            ? (r.parts.isEmpty ? 'None' : r.parts.join(', '))
            : w.partRequested
            ? 'Part ordered'
            : 'None yet',
      ),
    ];
    final timeline = woTimeline(w, people, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: sm.soft, borderRadius: BorderRadius.circular(16)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              BmsIcon(BmsIcons.note, size: 16, color: sm.linkText, strokeWidth: 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      'Your report',
                      style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      report,
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (var row = 0; row < facts.length; row += 2)
          Row(
            spacing: 8,
            children: [
              for (final f in facts.skip(row).take(2))
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: t.surf,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          f.$1,
                          style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          f.$2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        if (timeline.isNotEmpty)
          SmTimeline(
            circle: 26,
            titleSize: 13,
            items: [
              for (final e in timeline)
                SmTimelineItem(
                  title: e.title,
                  subtitle: e.subtitle,
                  tone: e.tone,
                  icon: switch (e.tone) {
                    BmsTone.bad => BmsIcons.alert,
                    BmsTone.info => BmsIcons.clock,
                    _ => BmsIcons.check,
                  },
                ),
            ],
          ),
        SmSecondaryButton(
          label: 'Open full work order',
          icon: BmsIcons.wo,
          height: 46,
          radius: 14,
          onPressed: onOpen,
        ),
      ],
    );
  }
}
