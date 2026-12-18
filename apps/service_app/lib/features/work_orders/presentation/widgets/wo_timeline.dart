import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';

/// Who acted on a timeline row (v2 three-lane timeline).
enum WoLane { station, you, engineer }

/// Lane-based Timeline card (v2): time, lane avatar, "what · who", Done/Now/Next tag.
/// Events run oldest first; open orders get a "Now" marker and upcoming steps.
class WoTimeline extends StatelessWidget {
  const WoTimeline({super.key, required this.workOrder, required this.now});
  final WorkOrder workOrder;
  final DateTime now;

  static const double rowHeight = 31;

  WoLane _lane(WorkOrderEvent e) {
    final wo = workOrder;
    final title = e.title.toLowerCase();
    if (title.startsWith('reported')) return WoLane.station;
    final a = e.actorName;
    if (a != null && wo.assigneeName != null && a == wo.assigneeName) return WoLane.engineer;
    if (title.contains('accepted') ||
        title.contains('arrived') ||
        title.contains('repair') ||
        title.contains('on hold') ||
        title.contains('marked fixed') ||
        title.contains('en route')) {
      return WoLane.engineer;
    }
    if (title.contains('confirmed')) return WoLane.station;
    return WoLane.you;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final ink = Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0A0C0F) : const Color(0xFFFFFFFF);
    final engInitials = wo.assigneeName == null ? 'E' : SvcFormat.initials(wo.assigneeName!);
    final eng = SvcFormat.first(wo.assigneeName);
    final lanes = <WoLane, ({String l, String who, String ini, Color c, Color bg, Color ink})>{
      WoLane.station: (l: 'Station', who: 'Station', ini: 'ST', c: t.warn, bg: t.warnBg, ink: ink),
      WoLane.you: (l: 'You', who: 'You', ini: 'SM', c: t.accText, bg: t.chip, ink: ink),
      WoLane.engineer: (
        l: 'Engineer',
        who: eng.isEmpty ? 'Engineer' : eng,
        ini: engInitials,
        c: t.text,
        bg: t.surf2,
        ink: t.bg,
      ),
    };

    // (time, lane, label, state 0=done 1=now 2=next)
    final rows = <(String, WoLane, String, int)>[
      for (final e in wo.events) (BmsFormat.hm(e.at), _lane(e), e.title, 0),
    ];
    if (wo.status.isOpen) {
      if (rows.isNotEmpty) {
        final last = rows.removeLast();
        rows.add((last.$1, last.$2, last.$3, 1));
      }
      if (wo.status == WorkOrderStatus.resolved) {
        rows.add(('now', WoLane.you, 'Verify', 1));
      } else {
        rows.add(('next', WoLane.you, 'Verify', 2));
      }
      rows.add(('then', WoLane.station, 'Confirm', 2));
    }
    final doneCount = rows.where((r) => r.$4 != 2).length;
    final frac = rows.isEmpty ? 0.0 : (doneCount / rows.length).clamp(0.0, 1.0);
    // Shared lane legend (only the lanes that appear).
    final used = {for (final r in rows) r.$2};

    Widget row((String, WoLane, String, int) r) {
      final (time, lane, label, st) = r;
      final ln = lanes[lane]!;
      final done = st == 0, nowS = st == 1, next = st == 2;
      return SizedBox(
        height: rowHeight,
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                time,
                style: SvcText.s(11, color: t.mute, weight: FontWeight.w600),
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done || nowS ? ln.c : t.surf,
                shape: BoxShape.circle,
                border: Border.all(color: ln.c, width: 2),
                boxShadow: nowS ? [BoxShadow(color: ln.bg, spreadRadius: 4)] : null,
              ),
              child: Text(
                ln.ini.length > 2 ? ln.ini.substring(0, 2) : ln.ini,
                style: SvcText.s(8, color: done || nowS ? ln.ink : ln.c, weight: FontWeight.w800, height: 1),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$label '),
                    TextSpan(
                      text: '· ${ln.who}',
                      style: TextStyle(fontWeight: FontWeight.w600, color: t.mute),
                    ),
                  ],
                ),
                style: SvcText.s(13, color: next ? t.mute : t.text, weight: nowS ? FontWeight.w800 : FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: done ? t.bg : (nowS ? ln.bg : Colors.transparent),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                done ? 'Done' : (nowS ? 'Now' : 'Next'),
                style: SvcText.s(10, color: nowS ? ln.c : t.mute, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Timeline', style: SvcText.strong(14, t.text))),
              for (final k in WoLane.values)
                if (used.contains(k))
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(2, 2, 7, 2),
                      decoration: BoxDecoration(color: lanes[k]!.bg, borderRadius: BorderRadius.circular(999)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: lanes[k]!.c, shape: BoxShape.circle),
                            child: Text(
                              lanes[k]!.ini.length > 2 ? lanes[k]!.ini.substring(0, 2) : lanes[k]!.ini,
                              style: SvcText.s(7, color: lanes[k]!.ink, weight: FontWeight.w800, height: 1),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            lanes[k]!.l,
                            style: SvcText.s(10, color: lanes[k]!.c, weight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Positioned(
                left: 52,
                top: 14,
                bottom: 14,
                width: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, frac, frac, 1],
                      colors: [t.accText, t.accText, t.surf2, t.surf2],
                    ),
                  ),
                ),
              ),
              Column(children: [for (final r in rows) row(r)]),
            ],
          ),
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
                      color: i < step ? t.accText : (i == step ? (hold ? t.warn : t.mute) : t.surf2),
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
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Step $step of 8 · $label',
                      style: SvcText.s(12, color: t.text, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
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
