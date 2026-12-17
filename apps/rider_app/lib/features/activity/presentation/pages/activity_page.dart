import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/activity_models.dart';
import '../cubit/activity_cubit.dart';

/// 09 Activity & Impact (tab label "Activity", page title "Your impact").
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ActivityCubit, ActivityState>(
          builder: (context, s) {
            final cubit = context.read<ActivityCubit>();
            return RefreshIndicator(
              color: t.accText,
              backgroundColor: t.surf,
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, BmsNavBar.reservedHeight + 8),
                children: [
                  FadeUp(
                    child: _Header(period: s.period, onChanged: cubit.setPeriod),
                  ),
                  const SizedBox(height: 14),
                  ..._impact(context, s, cubit),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 3,
                    child: RiderSegmented<ActivityKind>(
                      semanticLabel: 'History',
                      value: s.tab,
                      onChanged: cubit.setTab,
                      track: t.surf,
                      bordered: true,
                      padding: 4,
                      radius: 16,
                      innerRadius: 12,
                      height: 38,
                      shadow: false,
                      selectedColor: t.acc,
                      selectedText: RiderColors.ink,
                      segments: [for (final k in ActivityKind.values) RiderSegment(k, k.label)],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ..._history(context, s, cubit),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _impact(BuildContext context, ActivityState s, ActivityCubit cubit) {
    final stats = s.impact;
    if (s.impactStatus == LoadStatus.failure) {
      return [BmsErrorState(message: s.impactError ?? 'Something went wrong.', onRetry: cubit.loadImpact)];
    }
    if (stats == null) return [const BmsLoadingList(count: 2, itemHeight: 140)];
    return [
      FadeUp(step: 1, child: _HeroCard(stats: stats)),
      const SizedBox(height: 14),
      FadeUp(step: 2, child: _Milestone(stats: stats)),
    ];
  }

  List<Widget> _history(BuildContext context, ActivityState s, ActivityCubit cubit) {
    switch (s.historyStatus) {
      case LoadStatus.loading:
        return [const BmsLoadingList(count: 2, itemHeight: 80)];
      case LoadStatus.failure:
        return [BmsErrorState(message: s.historyError ?? 'Something went wrong.', onRetry: cubit.loadHistory)];
      case LoadStatus.ready:
        if (s.history.isEmpty) {
          return [
            BmsEmptyState(
              title: 'No ${s.tab.label.toLowerCase()} yet',
              message: 'Your ${s.tab.label.toLowerCase()} will show up here.',
              icon: RiderIcons.activity,
            ),
          ];
        }
        final showLatest = s.tab == ActivityKind.swap;
        final rest = showLatest ? s.history.skip(1).toList() : s.history;
        return [
          if (showLatest) FadeUp(step: 4, child: _LatestSwap(entry: s.history.first)),
          if (showLatest && rest.isNotEmpty) const SizedBox(height: 14),
          if (rest.isNotEmpty) FadeUp(step: 5, child: _EntryList(entries: rest)),
        ];
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.period, required this.onChanged});
  final ImpactPeriod period;
  final ValueChanged<ImpactPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'Your impact',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.84, color: t.text),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.surf,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.line),
          ),
          child: Row(
            children: [
              for (final p in ImpactPeriod.values)
                Semantics(
                  selected: p == period,
                  button: true,
                  label: p.label,
                  excludeSemantics: true,
                  child: BmsPressable(
                    style: BmsPressStyle.filter, // filters keep their established press
                    key: ValueKey(p),
                    onTap: () => onChanged(p),
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p == period ? t.text : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        p.label,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p == period ? t.bg : t.mute),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.stats});
  final ImpactStats stats;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final hi = stats.highlightIndex;
    final periodWord = switch (stats.period) {
      ImpactPeriod.day => 'today',
      ImpactPeriod.week => 'this week',
      ImpactPeriod.month => 'this month',
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: r.heroCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: r.heroLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CO₂ saved in total', style: TextStyle(fontSize: 13, color: r.heroMute)),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: stats.co2TotalKg.toStringAsFixed(1)),
                          TextSpan(
                            text: ' kg',
                            style: TextStyle(fontSize: 18, color: r.heroMute),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 40,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.6,
                        color: r.heroText,
                      ),
                    ),
                    Text(
                      '+${RiderFormat.kg(stats.co2ThisMonthKg)} this month',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: r.heroAcc),
                    ),
                  ],
                ),
              ),
              LoopAnimation(
                duration: const Duration(seconds: 2),
                reverse: true,
                curve: Curves.easeInOut,
                still: 0.5,
                builder: (_, v, child) => Transform.rotate(
                  angle: (v * 12 - 6) * 3.14159 / 180,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
                child: BmsIcon(RiderIcons.leaf, size: 44, color: r.heroAcc, strokeWidth: 1.8),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            label:
                'CO2 saved per ${stats.period == ImpactPeriod.week ? 'day' : 'period'} $periodWord, '
                'highest on ${stats.barLabels.isEmpty ? '' : stats.barLabels[hi]}',
            excludeSemantics: true,
            child: SizedBox(
              height: 136,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < stats.bars.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 110,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey('${stats.period}-$i'),
                                tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                                duration: Duration(milliseconds: 1100 + 70 * i),
                                curve: BmsMotion.emphasized,
                                builder: (_, g, _) => FractionallySizedBox(
                                  heightFactor: (stats.bars[i] * g).clamp(0.02, 1),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: i == hi ? RiderColors.lime : r.barSoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            i < stats.barLabels.length ? stats.barLabels[i] : '',
                            style: TextStyle(fontSize: 11, color: r.heroMute),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone({required this.stats});
  final ImpactStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Next milestone · ${stats.nextMilestoneKg.toStringAsFixed(0)} kg',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: t.text),
                ),
              ),
              Text('${RiderFormat.kg(stats.toMilestoneKg)} to go', style: TextStyle(fontSize: 13, color: t.mute)),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion(context) ? stats.milestoneProgress : 0, end: stats.milestoneProgress),
            duration: const Duration(milliseconds: 1400),
            curve: BmsMotion.emphasized,
            builder: (_, v, _) => BmsProgressBar(
              value: v,
              height: 8,
              color: t.acc,
              track: t.surf2,
              semanticLabel: '${(stats.milestoneProgress * 100).round()} percent to the next milestone',
            ),
          ),
          const SizedBox(height: 10),
          Text('${stats.totalSwaps} swaps so far', style: TextStyle(fontSize: 12, color: t.mute)),
        ],
      ),
    );
  }
}

class _LatestSwap extends StatelessWidget {
  const _LatestSwap({required this.entry});
  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const stages = ['Auth', 'Unlock', 'Return', 'Pickup'];
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.stationName,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                    ),
                    Text(_sub(entry), style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
              if (entry.hasInvoice) _InvoiceLink(entry: entry, label: 'Invoice ↓'),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            label: 'All stages complete: ${stages.join(', ')}',
            excludeSemantics: true,
            child: Column(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < stages.length; i++) ...[
                      if (i > 0) Expanded(child: Container(height: 2, color: t.acc)),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [for (final s in stages) Text(s, style: TextStyle(fontSize: 11, color: t.mute))],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _sub(ActivityEntry e) => [RiderFormat.dayDotTime(e.at, DateTime.now()), ?e.tag].join(' · ');

class _EntryList extends StatelessWidget {
  const _EntryList({required this.entries});
  final List<ActivityEntry> entries;

  static String iconFor(ActivityKind k) => switch (k) {
    ActivityKind.swap => RiderIcons.swap,
    ActivityKind.reservation => RiderIcons.bookmark,
    ActivityKind.charging => RiderIcons.plug,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const RiderDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: BmsIcon(iconFor(entries[i].kind), size: 16, color: t.accText, strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entries[i].stationName,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: t.text),
                        ),
                        Text(
                          [_sub(entries[i]), ?entries[i].detail].join(' · '),
                          style: TextStyle(fontSize: 12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  if (entries[i].hasInvoice) _InvoiceLink(entry: entries[i], label: 'Invoice'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvoiceLink extends StatelessWidget {
  const _InvoiceLink({required this.entry, required this.label});
  final ActivityEntry entry;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      label: 'Invoice for ${entry.stationName}',
      excludeSemantics: true,
      child: BmsPressable(
        onTap: () => _show(context),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.accText),
          ),
        ),
      ),
    );
  }

  Future<void> _show(BuildContext context) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.text),
            ),
            Text(entry.id.toUpperCase(), style: TextStyle(fontSize: 13, color: t.mute)),
            const SizedBox(height: 14),
            BmsKeyValue(label: 'Station', value: entry.stationName),
            BmsKeyValue(label: 'Date', value: RiderFormat.dateLong(entry.at)),
            BmsKeyValue(label: 'Type', value: entry.kind.label),
            if (entry.tag != null) BmsKeyValue(label: 'Details', value: entry.tag!),
            BmsKeyValue(
              label: 'Billing',
              value: entry.kind == ActivityKind.swap ? 'Monthly plan · included' : (entry.tag ?? '—'),
            ),
            const SizedBox(height: 18),
            BmsButton(label: 'Close', height: 52, onPressed: () => Navigator.of(ctx).pop()),
          ],
        ),
      );
    },
  );
}
