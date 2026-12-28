import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

<<<<<<< Updated upstream
=======
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_battery.dart';
>>>>>>> Stashed changes
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';

/// Short station name (`Porter3 · Vyttila Hub` → `Porter3`).
String shortStation(StationStock s) => shortStationName(s.stationName);

/// `Porter3 · Vyttila Hub` → `Porter3`.
String shortStationName(String name) => name.split(' · ').first;

/// Stock tag: (label, tone).
(String, BmsTone) stockTag(StationStock s) {
  if (!s.online) return ('Offline · last known', BmsTone.mute);
  if (s.lowStock) return ('Low stock · ${s.ready} ready', BmsTone.warn);
  return ('Healthy', BmsTone.ok);
}

/// Station stock card with stacked bar + legend; low-stock cards offer a request.
class StockCard extends StatelessWidget {
  const StockCard({super.key, required this.stock, required this.onRequest});
  final StationStock stock;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
<<<<<<< Updated upstream
    final s = stock;
    final (tag, tone) = stockTag(s);
    final parts = [
      (s.ready, t.hRing, 'ready'),
      (s.charging, t.info, 'charging'),
      (s.empty, t.line2, 'empty'),
      (s.fault, t.bad, 'fault'),
    ].where((p) => p.$1 > 0).toList();
    return SmCard(
      borderColor: s.lowStock ? t.warn : t.line,
      borderWidth: 1.5,
=======
    final sm = context.sm;
    int sum(int Function(StationStock) f) => stock.fold(0, (a, s) => a + f(s));
    final ready = sum((s) => s.ready);
    final charging = sum((s) => s.charging);
    final fault = sum((s) => s.fault);
    final empty = sum((s) => s.empty);
    final packs = ready + charging + fault;
    final bays = packs + empty;
    final incoming = requests
        .where((r) => r.stage == TransferStage.approved || r.stage == TransferStage.onTheWay)
        .fold(0, (a, r) => a + r.quantity);
    final low = stock.where((s) => s.lowStock).length;
    final readyShare = packs == 0 ? 0 : (ready * 100 / packs).round();
    return SmCard(
      radius: 24,
      padding: EdgeInsets.zero,
>>>>>>> Stashed changes
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
<<<<<<< Updated upstream
          Row(
            spacing: 10,
            children: [
              SmIconTile(icon: BmsIcons.pin, tone: tone, size: 36, radius: 12, iconSize: 18),
              Expanded(
                child: Text(
                  s.stationName,
                  style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
              ),
              SmTag(label: tag, tone: tone, radius: 8),
            ],
          ),
          Semantics(
            label: parts.map((p) => '${p.$1} ${p.$3}').join(', '),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 12,
                child: Row(
                  spacing: 3,
                  children: [
                    for (final p in parts)
                      Expanded(
                        flex: p.$1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: p.$2, borderRadius: BorderRadius.circular(4)),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final p in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: p.$2, borderRadius: BorderRadius.circular(2)),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${p.$1}',
                            style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' ${p.$3}'),
                        ],
                      ),
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
            ],
          ),
          if (s.lowStock)
            SmPrimaryButton.compact(
              label: 'Request packs for ${shortStation(s)}',
              icon: BmsIcons.box,
              onPressed: onRequest,
            ),
=======
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'ALL PACKS · ${stock.length} stations · $readyShare% ready',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BmsType.caption.copyWith(
                      color: t.mute,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const _LivePill(),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: t.line),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Semantics(
                  label:
                      '$packs packs in $bays bays across ${stock.length} stations, live. '
                      '$ready ready, $empty empty, $fault faults',
                  excludeSemantics: true,
                  child: Row(
                    spacing: 14,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text('$packs', style: SmType.heroMetric(44).copyWith(color: t.text, height: 1)),
                          Text(
                            'Total packs',
                            style: BmsType.caption.copyWith(color: t.mute, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Expanded(
                        child: _StatStrip(
                          children: [
                            _OverviewTile(dot: sm.ready, value: '$ready', label: 'Ready', color: sm.ready),
                            _OverviewTile(dot: sm.track, value: '$empty', label: 'Empty', color: t.mute),
                            _OverviewTile(dot: sm.fault, value: '$fault', label: 'Faults', color: sm.fault),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _StatStrip(
                  children: [
                    _OverviewTile(icon: SmIcons.tick, value: '$ready', label: 'Ready to swap', color: sm.linkText),
                    _OverviewTile(
                      icon: BmsIcons.truck,
                      value: '$incoming',
                      label: 'On the way',
                      color: incoming == 0 ? t.mute : sm.charging,
                    ),
                    _OverviewTile(
                      icon: SmIcons.alertTriangle,
                      value: '$low',
                      label: low == 1 ? 'Station low' : 'Stations low',
                      color: low == 0 ? t.mute : sm.reserved,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded outlined strip of equal cells with hairline dividers.
class _StatStrip extends StatelessWidget {
  const _StatStrip({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.sm.soft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.line),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) VerticalDivider(width: 1, thickness: 1, color: t.line, indent: 10, endIndent: 10),
              Expanded(child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// "● Live" with a softly pulsing dot.
class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: context.smTint(sm.ready), borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Pulse(
            color: sm.ready.withValues(alpha: 0.6),
            circle: true,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: sm.ready, shape: BoxShape.circle),
            ),
          ),
          Text(
            'Live',
            style: BmsType.caption.copyWith(color: sm.linkText, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Stat cell: a status dot or icon beside the value, small label below.
class _OverviewTile extends StatelessWidget {
  const _OverviewTile({this.icon, this.dot, required this.value, required this.label, required this.color});
  final String? icon;
  final Color? dot;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          spacing: 3,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                if (icon != null) BmsIcon(icon!, size: 16, color: color, strokeWidth: 2.2),
                if (dot != null)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                  ),
                Text(value, style: SmType.metric(22).copyWith(color: t.text, height: 1)),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// One card per station, low stock first.
class StockList extends StatelessWidget {
  const StockList({super.key, required this.stock, required this.onRequest});
  final List<StationStock> stock;
  final ValueChanged<StationStock> onRequest;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [for (final s in stock) StockRow(stock: s, onRequest: () => onRequest(s))],
  );
}

/// One station card: name and area, status pill, then count chips with mini
/// batteries. Low-stock cards offer a one-tap request; the others open the
/// same request sheet from the chevron.
class StockRow extends StatelessWidget {
  const StockRow({super.key, required this.stock, required this.onRequest});
  final StationStock stock;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final s = stock;
    final area = _area(s.stationName);
    final (pill, pillColor) = !s.online
        ? ('Offline', t.mute)
        : s.lowStock
        ? ('Low stock', sm.reserved)
        : ('Healthy', sm.linkText);
    final counts = [
      (SmPackStatus.ready, s.ready, 'ready', sm.ready),
      (SmPackStatus.charging, s.charging, 'charging', sm.charging),
      (SmPackStatus.fault, s.fault, s.fault == 1 ? 'fault' : 'faults', sm.fault),
      (SmPackStatus.empty, s.empty, 'empty', t.mute),
    ];
    final chips = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final c in counts)
          if (c.$2 > 0 || c.$1 == SmPackStatus.ready) _CountChip(status: c.$1, count: c.$2, label: c.$3, color: c.$4),
      ],
    );
    return Semantics(
      container: true,
      label:
          '${s.stationName}, $pill, ${_packs(s)} packs: '
          '${counts.map((c) => '${c.$2} ${c.$3}').join(', ')}',
      child: SmCard(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        onTap: s.online && !s.lowStock ? onRequest : null,
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(
                          shortStation(s),
                          style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          [if (area.isNotEmpty) area, '${_packs(s)} packs'].join(' · '),
                          style: BmsType.caption.copyWith(color: t.mute, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  _Pill(label: s.online ? pill : 'Offline · last known', color: pillColor),
                ],
              ),
              Divider(height: 1, thickness: 1, color: t.line),
              Opacity(
                opacity: s.online ? 1 : 0.5,
                child: s.lowStock
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 10,
                        children: [
                          Expanded(child: chips),
                          SmPrimaryButton.compact(
                            label: 'Request',
                            icon: BmsIcons.plus,
                            height: 44,
                            expand: false,
                            onPressed: onRequest,
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: chips),
                          if (s.online) BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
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

/// Tinted count chip: mini battery, bold count and label.
class _CountChip extends StatelessWidget {
  const _CountChip({required this.status, required this.count, required this.label, required this.color});
  final SmPackStatus status;
  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: context.smTint(color),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          SmBattery.sideways(status: status, scale: 0.85),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$count',
                  style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                ),
                TextSpan(text: ' $label'),
              ],
            ),
            style: BmsType.caption.copyWith(color: t.mute, fontSize: 12, fontWeight: FontWeight.w600),
          ),
>>>>>>> Stashed changes
        ],
      ),
    );
  }
}
