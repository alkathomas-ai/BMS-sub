import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_sheet.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';
import '../../../stations/domain/station_health.dart';
import '../../domain/home_metrics.dart';
import '../cubit/home_cubit.dart';

/// Batteries ring card; tap opens [BatteriesSheet].
class BatteriesCard extends StatelessWidget {
  const BatteriesCard({super.key, required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final s = state;
    return Semantics(
      button: true,
      label: 'Batteries: ${s.packs} packs, see details',
      excludeSemantics: true,
      child: SmCard(
        onTap: () => showBatteriesSheet(context, s),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(
              'Batteries',
              style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
            ),
            Center(
              child: SmRing(
                size: 66,
                thickness: 8,
                // Empty bays show as track, so the ring reads "how full".
                total: s.packs + s.empty,
                slices: [SmSlice(s.ready, sm.ready), SmSlice(s.charging, sm.charging), SmSlice(s.faulted, sm.fault)],
                center: SmRingCenter('${s.packs}', 'packs', fontSize: 18),
              ),
            ),
            SmBatteryKey(
              statuses: const [SmPackStatus.ready, SmPackStatus.charging, SmPackStatus.fault],
              counts: {SmPackStatus.ready: s.ready, SmPackStatus.charging: s.charging, SmPackStatus.fault: s.faulted},
              center: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Swaps today: total, change vs yesterday (derived) and bars by hour.
class SwapsTodayCard extends StatelessWidget {
  const SwapsTodayCard({super.key, required this.state, required this.now});
  final HomeState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final total = state.swapsToday;
    final seed = HomeMetrics.seedOf(state.stations);
    // DERIVED: no history API, see HomeMetrics.
    final series = HomeMetrics.swapsByHour(total: total, now: now, seed: seed);
    final change = HomeMetrics.changeVsYesterday(seed);
    final changeText = change >= 0 ? '+$change%' : '−${change.abs()}%';
    final peak = HomeMetrics.hourLabel(series.peakHour);
    return SmCard(
      semanticLabel: '$total swaps today, $changeText vs yesterday, peak at $peak',
      padding: const EdgeInsets.all(12),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(
              'Swaps today',
              style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 6,
              children: [
                Text(
                  '$total',
                  style: SmType.metric(26).copyWith(color: t.text),
                ),
                Text(
                  changeText,
                  style: BmsType.caption.copyWith(
                    color: change >= 0 ? sm.linkText : sm.fault,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            SmBars(
              // A List<num> on purpose: SmBars reduces with math.max, which throws on a List<int>.
              values: <num>[...series.values],
              height: 38,
              startLabel: HomeMetrics.hourLabel(HomeMetrics.firstHour).replaceAll(' ', ''),
              endLabel: 'Now',
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showBatteriesSheet(BuildContext context, HomeState state) => showSmSheet<void>(
  context,
  builder: (sheet) => BatteriesSheet(
    state: state,
    onRequestPacks: () {
      Navigator.of(sheet).pop();
      context.go(Routes.inventory);
    },
    onViewStations: () {
      Navigator.of(sheet).pop();
      context.go(Routes.stations);
    },
  ),
);

/// Batteries bottom sheet (brief §3.1): status tiles, per-station bars,
/// health and heat, and the Request packs / View stations buttons.
class BatteriesSheet extends StatelessWidget {
  const BatteriesSheet({super.key, required this.state, required this.onRequestPacks, required this.onViewStations});
  final HomeState state;
  final VoidCallback onRequestPacks;
  final VoidCallback onViewStations;

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final s = state;
    final n = s.stations.length;
    final health = HomeMetrics.avgHealth(s.stations);
    final hot = HomeMetrics.hotPacks(s.stations);
    String pct(int v) => '${HomeMetrics.percent(v, s.packs)}% of packs';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SmSheetHeader(
          title: 'Batteries',
          subtitle: '${s.packs} packs across $n ${n == 1 ? 'station' : 'stations'} · live',
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: SmStatTile(
                value: '${s.ready}',
                label: 'Ready',
                sub: pct(s.ready),
                color: sm.linkText,
                tinted: true,
              ),
            ),
            Expanded(
              child: SmStatTile(
                value: '${s.charging}',
                label: 'Charging',
                sub: pct(s.charging),
                color: sm.charging,
                tinted: true,
              ),
            ),
            Expanded(
              child: SmStatTile(
                value: '${s.faulted}',
                label: 'Faulted',
                sub: pct(s.faulted),
                color: sm.fault,
                tinted: true,
              ),
            ),
          ],
        ),
        const SmSectionLabel('By station'),
        for (final st in s.stations) _StationBar(station: st),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _FactTile(
                icon: SmIcons.shieldCheck,
                iconColor: sm.linkText,
                value: health == null ? '–' : '$health%',
                label: 'Avg battery health',
              ),
            ),
            Expanded(
              child: _FactTile(
                icon: SmIcons.thermometer,
                iconColor: hot == 0 ? sm.linkText : sm.reserved,
                value: hot == 0 ? 'None hot' : '$hot hot',
                label: 'Above ${HomeMetrics.hotC.round()} °C now',
              ),
            ),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: SmSecondaryButton(
                label: 'Request packs',
                icon: SmIcons.package,
                height: 50,
                radius: 16,
                onPressed: onRequestPacks,
              ),
            ),
            Expanded(
              child: SmPrimaryButton(
                label: 'View stations',
                trailingIcon: BmsIcons.chevron,
                height: 50,
                radius: 16,
                onPressed: onViewStations,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StationBar extends StatelessWidget {
  const _StationBar({required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final st = station;
    final packs = st.ready + st.charging + st.faulted;
    final note = !st.isOnline
        ? 'Offline · last known'
        : StationHealth.of(st) == StationHealth.lowStock
        ? '$packs packs · low stock'
        : '$packs packs';
    final counts = '${st.ready} ready · ${st.charging} charging · ${st.faulted} fault';
    return Semantics(
      label: '${st.name}, $note, $counts',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  st.name,
                  style: BmsType.meta.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              Text(note, style: BmsType.meta.copyWith(color: t.mute, fontSize: 13)),
            ],
          ),
          Opacity(
            opacity: st.isOnline ? 1 : 0.55,
            child: SmStackedBar(
              slices: [
                SmSlice(st.ready, sm.ready),
                SmSlice(st.charging, sm.charging),
                SmSlice(st.faulted, sm.fault),
              ],
            ),
          ),
          Row(
            spacing: 12,
            children: [
              for (final c in ['${st.ready} ready', '${st.charging} charging', '${st.faulted} fault'])
                Text(c, style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Flat grey fact tile: icon on the left, value over a small label.
class _FactTile extends StatelessWidget {
  const _FactTile({required this.icon, required this.iconColor, required this.value, required this.label});
  final String icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$label, $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
        child: Row(
          spacing: 10,
          children: [
            BmsIcon(icon, size: 20, color: iconColor),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
