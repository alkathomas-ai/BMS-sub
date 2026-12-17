import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';
import '../../domain/swap_summary.dart';

/// Summary hero: swaps + revenue, completion bar and legend.
class SwapSummaryHero extends StatelessWidget {
  const SwapSummaryHero({super.key, required this.summary});
  final SwapSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final s = summary;
    Widget metric(String icon, Color color, String value, String label) => Expanded(
      child: Row(
        spacing: 10,
        children: [
          SmIconTile(
            icon: icon,
            size: 44,
            radius: 14,
            iconSize: 22,
            background: context.smTint(color),
            foreground: color,
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: SmType.metric(28).copyWith(color: t.text)),
                ),
                Text(
                  label,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    Widget legend(Color c, int n, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
        ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$n',
                style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
              ),
              TextSpan(text: ' $label'),
            ],
          ),
          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
        ),
      ],
    );
    final muted = BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500);
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 10,
            children: [
              metric(BmsIcons.cycle, sm.linkText, '${s.completed}', 'swaps'),
              metric(SmIcons.rupee, sm.reserved, BmsFormat.inr(s.revenue), 'revenue'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${s.attempts} attempts', style: muted),
              Text('${s.completionPercent}% completed', style: muted),
            ],
          ),
          Semantics(
            label: '${s.completed} completed, ${s.rejected} rejected, ${s.interrupted} interrupted',
            child: SizedBox(
              height: 10,
              child: Row(
                spacing: 3,
                children: [
                  if (s.completed > 0)
                    Expanded(
                      flex: s.completed,
                      child: GrowX(child: _seg(sm.ready)),
                    ),
                  if (s.rejected > 0)
                    Flexible(
                      flex: s.rejected,
                      child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 10), child: _seg(sm.reserved)),
                    ),
                  if (s.interrupted > 0)
                    Flexible(
                      flex: s.interrupted,
                      child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 8), child: _seg(sm.fault)),
                    ),
                ],
              ),
            ),
          ),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              legend(sm.ready, s.completed, 'completed'),
              legend(sm.reserved, s.rejected, 'rejected'),
              legend(sm.fault, s.interrupted, 'interrupted'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _seg(Color c) => DecoratedBox(
    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5)),
    child: const SizedBox.expand(),
  );
}

/// One swap row with the pack exchange strip.
class SwapRow extends StatelessWidget {
  const SwapRow({super.key, required this.record});
  final SwapRecord record;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final r = record;
    final (color, fg) = switch (r.status) {
      SwapStatus.completed => (sm.ready, sm.linkText),
      SwapStatus.rejected => (sm.reserved, sm.reserved),
      SwapStatus.interrupted => (sm.fault, sm.fault),
    };
    final rider = SmRoles.withRole(r.riderName, SmRoles.rider);
    final completed = r.status == SwapStatus.completed;
    final amount = completed ? (r.amount > 0 ? r.amount : kSwapTariff) : 0;
    return SmCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              SmAvatar(SmFormat.initials(r.riderName), size: 36, fontSize: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      rider,
                      style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${r.vehicle} · ${BmsFormat.hm(r.at)}',
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              SmTag(
                label: r.status.label,
                tone: BmsTone.mute,
                radius: 8,
                background: context.smTint(color),
                foreground: fg,
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
            child: Row(
              spacing: 10,
              children: [
                _Pack(soc: r.packInSoc, id: r.packInId),
                const Expanded(child: _Connector()),
                _Pack(soc: r.packOutSoc, id: r.packOutId),
                Text(
                  BmsFormat.inr(amount),
                  style: BmsType.meta.copyWith(color: completed ? t.text : t.mute, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (r.reason != null)
            Row(
              spacing: 6,
              children: [
                BmsIcon(BmsIcons.alert, size: 13, color: fg, strokeWidth: 2.2),
                Expanded(
                  child: Text(r.reason!, style: BmsType.caption.copyWith(color: fg)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Pack extends StatelessWidget {
  const _Pack({required this.soc, required this.id});
  final int? soc;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final soc = this.soc;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        SmBattery.sideways(
          status: soc == null ? SmPackStatus.empty : (soc >= 50 ? SmPackStatus.ready : SmPackStatus.reserved),
          level: soc,
          scale: 2,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              soc == null ? '—' : '$soc%',
              style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w700),
            ),
            Text(
              id ?? 'not issued',
              style: BmsType.caption.copyWith(fontSize: 10, color: t.mute, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < (box.maxWidth / 8).floor(); i++) Container(width: 4, height: 2, color: t.line2),
              ],
            ),
          ),
        ),
        BmsIcon(SmIcons.arrowRight, size: 14, color: t.mute, strokeWidth: 2.2),
      ],
    );
  }
}

/// Empty list for a filter.
class SwapsEmpty extends StatelessWidget {
  const SwapsEmpty({super.key});

  @override
  Widget build(BuildContext context) => const SmEmpty(message: 'No swaps match this filter yet.', icon: BmsIcons.cycle);
}
