import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';

/// Timeline card (newest first): 10px dot in the entry colour, what / when.
class WoTimeline extends StatelessWidget {
  const WoTimeline({super.key, required this.workOrder, required this.now});
  final WorkOrder workOrder;
  final DateTime now;

  static BmsTone _tone(WorkOrderEvent e) {
    final t = e.title.toLowerCase();
    if (t.contains('escalat') || t.contains('not fixed') || t.contains('declined')) return BmsTone.bad;
    if (t.startsWith('on hold') || t.startsWith('reopened')) return BmsTone.warn;
    if (t.contains('assigned') || t.contains('part') || t.contains('accepted')) return BmsTone.info;
    if (t.contains('closed') || t.contains('resolved') || t.contains('confirmed')) return BmsTone.ok;
    if (e.status != null && e.status != WorkOrderStatus.unassigned) return statusTone(e.status!);
    return BmsTone.mute;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final entries = <(String, String, Color)>[
      for (final e in wo.events.reversed)
        (
          e.detail == null ? e.title : '${e.title} · ${e.detail}',
          '${SvcFormat.day(e.at, now)} ${BmsFormat.hm(e.at)}${e.actorName == null ? '' : ' · ${e.actorName}'}',
          _tone(e) == BmsTone.mute ? t.mute : t.tone(_tone(e)).$2,
        ),
      if (wo.asset.kind == AssetKind.bay)
        (
          'Bay locked out for riders',
          '${SvcFormat.day(wo.events.firstOrNull?.at ?? wo.createdAt, now)} '
              '${BmsFormat.hm(wo.events.firstOrNull?.at ?? wo.createdAt)} · System',
          t.bad,
        ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          for (final (i, (what, at, color)) in entries.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SvcDot(color: color, size: 10),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(what, style: SvcText.strong(14, t.text)),
                      Text(at, style: SvcText.s(12, color: t.mute)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 8-bar SM progress with "Step n of 8 · Label" / "Closed" caption.
class WoProgress8 extends StatelessWidget {
  const WoProgress8({super.key, required this.step, required this.label, this.hold = false});
  final int step;
  final String label;
  final bool hold;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Step $step of 8, $label',
          child: Row(
            children: [
              for (var i = 1; i <= 8; i++) ...[
                if (i > 1) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < step || (i == step && !hold) ? t.acc : (i == step ? t.warn : t.surf2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text('Step $step of 8 · $label', style: SvcText.s(12, color: t.mute)),
            ),
            Text('Closed', style: SvcText.s(12, color: t.mute)),
          ],
        ),
      ],
    );
  }
}

/// Step label for the SM progress bar.
String smStepLabel(WorkOrderStatus s) => switch (s) {
  WorkOrderStatus.unassigned => 'New',
  WorkOrderStatus.reopened => 'Reopened',
  WorkOrderStatus.escalated => 'Escalated',
  WorkOrderStatus.confirmed => 'Closed',
  _ => s.label,
};
