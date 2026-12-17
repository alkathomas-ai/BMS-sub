import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';

/// Short station name (`Station3 · Vyttila Hub` → `Station3`).
String shortStation(StationStock s) => shortStationName(s.stationName);

/// `Station3 · Vyttila Hub` → `Station3`.
String shortStationName(String name) => name.split(' · ').first;

/// `Station3 · Vyttila Hub` → `Vyttila Hub` (empty when there is no area).
String _area(String name) {
  final i = name.indexOf(' · ');
  return i < 0 ? '' : name.substring(i + 3);
}

/// Packs a station holds (empty bays are not packs).
int _packs(StationStock s) => s.ready + s.charging + s.fault;

/// Overview: a big pack count with a live dot, one thick bar of every bay
/// across my stations with a key, and three tiles for what needs attention.
/// Totals are the sum of the station rows below.
class InventoryOverview extends StatelessWidget {
  const InventoryOverview({super.key, required this.stock, required this.requests});
  final List<StationStock> stock;
  final List<PackRequest> requests;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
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
    final parts = [
      (SmPackStatus.ready, ready, sm.ready),
      (SmPackStatus.charging, charging, sm.charging),
      (SmPackStatus.fault, fault, sm.fault),
      (SmPackStatus.empty, empty, sm.track),
    ];
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Semantics(
            label: '$packs packs in $bays bays across ${stock.length} stations, live',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        'All packs',
                        style: BmsType.caption.copyWith(color: t.mute, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        spacing: 6,
                        children: [
                          Text(
                            '$packs',
                            style: SmType.heroMetric(40).copyWith(color: t.text),
                          ),
                          Flexible(
                            child: Text(
                              'in $bays bays · ${stock.length} stations',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BmsType.caption.copyWith(color: t.mute, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const _LivePill(),
              ],
            ),
          ),
          Semantics(
            label: parts.map((p) => '${p.$2} ${p.$1.label.toLowerCase()}').join(', '),
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                GrowX(
                  child: SizedBox(
                    height: 14,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 3,
                      children: [
                        for (final p in parts)
                          if (p.$2 > 0)
                            Expanded(
                              flex: p.$2,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: p.$3, borderRadius: BorderRadius.circular(5)),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final p in parts)
                      Expanded(
                        child: Row(
                          spacing: 5,
                          children: [
                            SmBattery.sideways(status: p.$1),
                            Flexible(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${p.$2}',
                                      style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                                    ),
                                    TextSpan(text: ' ${p.$1.label.toLowerCase()}'),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _OverviewTile(
                  icon: SmIcons.tick,
                  value: '$ready',
                  label: 'Ready to swap',
                  color: sm.linkText,
                ),
              ),
              Expanded(
                child: _OverviewTile(
                  icon: BmsIcons.truck,
                  value: '$incoming',
                  label: 'On the way',
                  color: incoming == 0 ? t.mute : sm.charging,
                ),
              ),
              Expanded(
                child: _OverviewTile(
                  icon: SmIcons.alertTriangle,
                  value: '$low',
                  label: low == 1 ? 'Station low' : 'Stations low',
                  color: low == 0 ? t.mute : sm.reserved,
                ),
              ),
            ],
          ),
        ],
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

/// Tinted tile: icon chip, big value, small label.
class _OverviewTile extends StatelessWidget {
  const _OverviewTile({required this.icon, required this.value, required this.label, required this.color});
  final String icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: context.smTint(color), borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(9)),
              child: BmsIcon(icon, size: 15, color: color, strokeWidth: 2.2),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: SmType.metric(22).copyWith(color: t.text, height: 1.1),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Every station's stock in one card: a row per station, low stock first.
class StockList extends StatelessWidget {
  const StockList({super.key, required this.stock, required this.onRequest});
  final List<StationStock> stock;
  final ValueChanged<StationStock> onRequest;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stock.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            StockRow(stock: stock[i], onRequest: () => onRequest(stock[i])),
          ],
        ],
      ),
    );
  }
}

/// One station: name and area, status pill, stacked bar of its bays and
/// counts with mini batteries. Low-stock rows offer a one-tap request.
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
      (SmPackStatus.ready, s.ready, 'ready'),
      (SmPackStatus.charging, s.charging, 'charging'),
      (SmPackStatus.fault, s.fault, 'fault'),
      (SmPackStatus.empty, s.empty, 'empty'),
    ];
    return Semantics(
      container: true,
      label:
          '${s.stationName}, $pill, ${_packs(s)} packs: '
          '${counts.map((c) => '${c.$2} ${c.$3}').join(', ')}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            ExcludeSemantics(
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(
                          shortStation(s),
                          style: BmsType.body.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          [if (area.isNotEmpty) area, '${_packs(s)} packs'].join(' · '),
                          style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _Pill(label: s.online ? pill : 'Offline · last known', color: pillColor),
                ],
              ),
            ),
            ExcludeSemantics(
              child: Opacity(
                opacity: s.online ? 1 : 0.5,
                child: SmStackedBar(
                  height: 10,
                  slices: [
                    SmSlice(s.ready, sm.ready),
                    SmSlice(s.charging, sm.charging),
                    SmSlice(s.fault, sm.fault),
                    SmSlice(s.empty, sm.track),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        for (final c in counts)
                          if (c.$2 > 0 || c.$1 == SmPackStatus.ready)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 5,
                              children: [
                                SmBattery.sideways(status: c.$1),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${c.$2}',
                                        style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                                      ),
                                      TextSpan(text: ' ${c.$3}'),
                                    ],
                                  ),
                                  style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                                ),
                              ],
                            ),
                      ],
                    ),
                  ),
                ),
                if (s.lowStock) SmLink('Request packs', onTap: onRequest) else const SizedBox.shrink(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: context.smTint(color), borderRadius: BorderRadius.circular(999)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(
          label,
          style: BmsType.caption.copyWith(color: color, fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
