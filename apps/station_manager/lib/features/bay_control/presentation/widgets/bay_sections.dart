import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/bay_series.dart';
import '../../domain/bay_timeline.dart';
import '../../domain/bay_view.dart';
import 'bay_hero.dart';

/// Three reading tiles under the hero.
class BayReadings extends StatelessWidget {
  const BayReadings({super.key, required this.view});
  final BayView view;

  @override
  Widget build(BuildContext context) {
    final p = view.bay.pack;
    if (p == null) return const SizedBox.shrink();
    final sm = context.sm;
    final charge = SmStatTile(value: '${p.soc}%', label: 'Charge', icon: BmsIcons.battery);
    final voltage = SmStatTile(value: '${p.voltage.toStringAsFixed(1)}V', label: 'Voltage', icon: BmsIcons.bolt);
    final temp = SmStatTile(
      value: '${p.tempC.round()}°',
      label: 'Temperature',
      icon: BmsIcons.temp,
      color: p.tempC > bayTempLimit ? sm.fault : null,
    );
    final cycles = SmStatTile(value: '${p.cycles}', label: 'Cycles', icon: BmsIcons.cycle);
    final tiles = switch (view.screen) {
      BayScreen.faultNew || BayScreen.fixInProgress => [charge, voltage, cycles],
      BayScreen.charging => [voltage, temp, cycles],
      _ => [temp, voltage, cycles],
    };
    return Row(
      spacing: 8,
      children: [for (final w in tiles) Expanded(child: w)],
    );
  }
}

/// The chart card: temperature today (faults), charge today (ready /
/// reserved) or the charge curve (charging). Series are derived, see
/// `bay_series.dart`.
class BayChartCard extends StatelessWidget {
  const BayChartCard({super.key, required this.view});
  final BayView view;

  @override
  Widget build(BuildContext context) {
    final p = view.bay.pack;
    if (p == null) return const SizedBox.shrink();
    final sm = context.sm;
    final now = view.now;
    switch (view.screen) {
      case BayScreen.faultNew || BayScreen.fixInProgress:
        final s = temperatureToday(p, now);
        final hot = p.tempC > bayTempLimit;
        return _ChartCard(
          title: 'Temperature today',
          note: '${s.rise >= 0 ? '+' : ''}${s.rise}° since ${BmsFormat.hm(s.start)}',
          noteColor: hot ? sm.fault : sm.linkText,
          chart: SmLineChart(
            points: s.points,
            color: sm.reserved,
            overColor: sm.fault,
            minY: 20,
            maxY: math.max(70, p.tempC + 5),
            limit: bayTempLimit,
            height: 80,
            startLabel: BmsFormat.hm(s.start),
            midLabel: 'Limit ${bayTempLimit.round()}°',
            endLabel: 'Now',
            semanticLabel: 'Temperature rose from ${s.points.first.round()} to ${p.tempC.round()} degrees today',
          ),
        );
      case BayScreen.charging:
        final plan = chargePlan(p, now);
        return _ChartCard(
          title: 'Charging now',
          note: 'Full at ${BmsFormat.hm(plan.fullAt)}',
          noteColor: sm.charging,
          chart: SmLineChart(
            points: plan.points,
            color: sm.charging,
            minY: 0,
            maxY: 100,
            solidUntil: plan.solidUntil,
            height: 80,
            startLabel: 'Plugged ${BmsFormat.hm(plan.plugged)}',
            midLabel: 'Now',
            endLabel: 'Full',
            semanticLabel: 'Charge ${p.soc}% now, full at ${BmsFormat.hm(plan.fullAt)}',
          ),
        );
      case BayScreen.ready || BayScreen.reserved:
        final c = chargeToday(p, now);
        final full = p.soc >= 95;
        final color = view.screen == BayScreen.reserved ? sm.reserved : sm.ready;
        return _ChartCard(
          title: 'Charge today',
          note: full ? 'Full since ${BmsFormat.hm(c.fullSince)}' : '${p.soc}% now',
          noteColor: sm.linkText,
          chart: SmLineChart(
            points: c.points,
            color: color,
            minY: 0,
            maxY: 100,
            height: 80,
            startLabel: BmsFormat.hm(c.start),
            midLabel: BmsFormat.hm(c.fullSince),
            endLabel: 'Now',
            semanticLabel: 'Charge today, ${p.soc}% now',
          ),
        );
      case BayScreen.empty:
        return const SizedBox.shrink();
    }
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.note, required this.noteColor, required this.chart});
  final String title;
  final String note;
  final Color noteColor;
  final Widget chart;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SmCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: BmsType.bodySm.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                note,
                style: BmsType.caption.copyWith(color: noteColor, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          chart,
        ],
      ),
    );
  }
}

/// Dashed amber "Not reported yet" card with the "what happens after you
/// report" tracker.
class NotReportedCard extends StatelessWidget {
  const NotReportedCard({super.key, required this.view});
  final BayView view;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final amber = sm.reserved;
    final since = view.bay.faultSince;
    final smInitials = SmRoles.initials(view.serviceManager);
    return CustomPaint(
      painter: _DashedRRect(color: amber, radius: 22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: context.smTint(amber), borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              spacing: 10,
              children: [
                Pulse(
                  color: amber.withValues(alpha: 0.5),
                  radius: 13,
                  enabled: !reduceMotion(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: amber, borderRadius: BorderRadius.circular(13)),
                    // Pure white on a solid status colour (brief rule).
                    child: const BmsIcon(SmIcons.alertTriangle, size: 20, color: Color(0xFFFFFFFF), strokeWidth: 2.2),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        'Not reported yet',
                        style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        [if (since != null) 'Found at ${BmsFormat.hm(since)}', 'no one is on it'].join(' · '),
                        style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SmPeopleTracker(
              avatar: 40,
              steps: [
                const SmTrackerStep(initials: 'You', label: 'Report', state: SmStepState.current, you: true),
                SmTrackerStep(initials: smInitials, label: 'Assigns', state: SmStepState.future),
                const SmTrackerStep(initials: 'EN', label: 'Engineer fixes', state: SmStepState.future),
              ],
            ),
            SmPeopleKey(
              people: [
                SmPerson(initials: smInitials, name: view.serviceManager, role: SmRoles.serviceManager),
                const SmPerson(initials: 'EN', name: 'Engineer', role: 'fixes it on site'),
              ],
            ),
            Text(
              'Reporting locks the bay, so no rider gets this pack.',
              style: BmsType.caption.copyWith(color: t.text, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  _DashedRRect({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect old) => old.color != color || old.radius != radius;
}

/// "Fix in progress" card: the work order id and the vertical timeline.
class FixInProgressCard extends StatelessWidget {
  const FixInProgressCard({super.key, required this.view, this.onOpen});
  final BayView view;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final id = view.activeWorkOrder?.id ?? view.bay.workOrderId ?? view.openIssue?.id;
    return SmCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SmSectionLabel(
            'Fix in progress',
            trailing: id == null
                ? null
                : BmsTap(
                    onTap: onOpen,
                    radius: 999,
                    semanticLabel: 'Open $id',
                    child: SmTag(label: id, tone: BmsTone.info),
                  ),
          ),
          BayTimeline(steps: fixTimeline(view)),
        ],
      ),
    );
  }
}

/// Vertical timeline: done steps tinted, the current one pulsing, future
/// ones dimmed. (SmTimeline has no current / future states, so this is a
/// private variant of it.)
class BayTimeline extends StatelessWidget {
  const BayTimeline({super.key, required this.steps});
  final List<FixStep> steps;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const circle = 32.0;
    final still = reduceMotion(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Opacity(
            opacity: steps[i].state == FixStepState.future ? 0.45 : 1,
            child: Semantics(
              label:
                  '${steps[i].title}${steps[i].subtitle == null ? '' : '. ${steps[i].subtitle}'}'
                  '${steps[i].state == FixStepState.current ? '. Now' : ''}',
              excludeSemantics: true,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: circle,
                      child: Column(
                        children: [
                          _dot(context, steps[i], circle, still),
                          Expanded(
                            child: Container(
                              width: 2,
                              constraints: const BoxConstraints(minHeight: 8),
                              color: i == steps.length - 1 ? Colors.transparent : t.line,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 5, 0, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              steps[i].title,
                              style: BmsType.meta.copyWith(color: t.text, fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            if (steps[i].subtitle != null && steps[i].subtitle!.isNotEmpty)
                              Text(
                                steps[i].subtitle!,
                                style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _dot(BuildContext context, FixStep s, double size, bool still) {
    final t = context.bms;
    final (bg, fg) = t.tone(s.effectiveTone);
    final dot = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: s.state == FixStepState.future ? t.surf : bg,
        shape: BoxShape.circle,
        border: s.state == FixStepState.future ? Border.all(color: t.line, width: 1.5) : null,
      ),
      child: BmsIcon(s.icon, size: 15, color: s.state == FixStepState.future ? t.mute : fg, strokeWidth: 2),
    );
    if (s.state != FixStepState.current) return dot;
    return Pulse(color: fg.withValues(alpha: 0.45), circle: true, enabled: !still, child: dot);
  }
}

/// Recent swaps at this bay (ready / reserved).
class RecentSwapsCard extends StatelessWidget {
  const RecentSwapsCard({super.key, required this.view});
  final BayView view;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final swaps = view.swaps.take(4).toList();
    return SmCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const SmSectionLabel('Recent swaps here', note: 'Today'),
          if (swaps.isEmpty)
            Text('No swaps at this bay yet today', style: BmsType.meta.copyWith(color: t.mute))
          else
            for (final s in swaps) _SwapRow(swap: s),
        ],
      ),
    );
  }
}

class _SwapRow extends StatelessWidget {
  const _SwapRow({required this.swap});
  final SwapRecord swap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final rider = SmRoles.withRole(swap.riderName, SmRoles.rider);
    final took = swap.status == SwapStatus.completed && swap.packOutId != null;
    final title = took ? '$rider took a pack' : '$rider · ${swap.status.label.toLowerCase()}';
    final sub = took
        ? 'Left at ${swap.packOutSoc ?? '–'}% · dropped one at ${swap.packInSoc}%'
        : swap.reason ?? 'Came in at ${swap.packInSoc}%';
    return Row(
      spacing: 10,
      children: [
        SmAvatar(SmRoles.initials(swap.riderName), size: 36, fontSize: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 1,
            children: [
              Text(
                title,
                style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w700),
              ),
              Text(sub, style: BmsType.caption.copyWith(color: t.mute, fontSize: 12)),
            ],
          ),
        ),
        Text(
          BmsFormat.hm(swap.at),
          style: BmsType.caption.copyWith(color: t.mute, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Charging tiles: time until swap-ready and cell balance.
class ChargingTiles extends StatelessWidget {
  const ChargingTiles({super.key, required this.view});
  final BayView view;

  @override
  Widget build(BuildContext context) {
    final p = view.bay.pack!;
    final sm = context.sm;
    final plan = chargePlan(p, view.now);
    // No cell-level data yet: balance is derived from pack temperature.
    final balanced = p.tempC <= 40;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: SmStatTile(
            value: plan.minutesToReady == 0 ? 'Now' : '${plan.minutesToReady} min',
            label: 'Until swap-ready',
            icon: BmsIcons.clock,
            color: sm.charging,
            tinted: true,
          ),
        ),
        Expanded(
          child: SmStatTile(
            value: balanced ? 'Normal' : 'Check',
            label: 'Cell balance',
            icon: BmsIcons.gauge,
            color: balanced ? sm.ready : sm.reserved,
            tinted: true,
          ),
        ),
      ],
    );
  }
}
