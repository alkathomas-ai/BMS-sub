import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';
import '../cubit/stations_cubit.dart';
import 'station_status.dart';

/// Home station-health card (122 wide): pin + name, 8-bay mini grid, "N of 8 live".
class StationHealthCard extends StatelessWidget {
  const StationHealthCard({super.key, required this.station, this.onTap});
  final Station station;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bays = station.bays.take(8).toList();
    final live = bays.where((b) => !station.isLocked(b) && b.state != BayState.empty).length;
    return SizedBox(
      width: 122,
      child: BmsCard(
        radius: 20,
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        semanticLabel: '${station.name}, $live of ${bays.length} live',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BmsIcon(BmsIcons.pin, size: 16, color: station.lockedCount > 0 ? t.bad : t.accText),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(station.name, style: SvcText.strong(14, t.text), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SvcGrid(
              columns: 4,
              gap: 4,
              children: [for (final b in bays) _MiniBattery(bay: b, locked: station.isLocked(b))],
            ),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$live', style: SvcText.strong(12, t.text)),
                  TextSpan(text: ' of ${bays.length} live'),
                ],
              ),
              style: SvcText.s(12, color: t.mute),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBattery extends StatelessWidget {
  const _MiniBattery({required this.bay, required this.locked});
  final Bay bay;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final empty = !locked && bay.state == BayState.empty;
    return Center(
      child: BmsBatteryCell(
        level: locked ? 1 : (empty ? 0 : (bay.pack?.soc ?? 0) / 100),
        color: locked ? t.bad : t.hRing,
        outline: locked ? t.bad : (empty ? t.line2 : t.hRing),
        width: 16,
        height: 22,
      ),
    );
  }
}

/// One cell of the 4-up count strip (value over caption).
class StationCount extends StatelessWidget {
  const StationCount({super.key, required this.value, required this.label, this.color});
  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: SvcText.strong(16, color ?? t.text)),
        const SizedBox(height: 1),
        Text(
          label,
          style: SvcText.s(10, color: t.mute, weight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Soft strip with four [StationCount]s (`t.soft`-style panel, radius 14).
class StationCountStrip extends StatelessWidget {
  const StationCountStrip({super.key, required this.counts});
  final List<StationCount> counts;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [for (final c in counts) Expanded(child: c)]),
    );
  }
}

/// Tinted pill with a dot: "1 fault", "All fine", "Installing".
class StationStatePill extends StatelessWidget {
  const StationStatePill({super.key, required this.status});
  final StationStatus status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: status.tint, borderRadius: BorderRadius.circular(999)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvcDot(color: status.color, size: 6),
        const SizedBox(width: 5),
        Text(
          status.label,
          style: SvcText.s(11, color: status.color, weight: FontWeight.w800),
        ),
      ],
    ),
  );
}

/// Square tinted tile holding the cabinet glyph (42 x 42, radius 14).
class StationGlyphTile extends StatelessWidget {
  const StationGlyphTile({super.key, required this.status});
  final StationStatus status;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(color: status.tint, borderRadius: BorderRadius.circular(14)),
    child: Center(child: BmsIcon(kStationGlyph, size: 20, color: status.color, strokeWidth: 2)),
  );
}

/// v2 station card: glyph tile + name/area + state pill, 4 counts, kit line
/// and "Open station".
class StationCard extends StatelessWidget {
  const StationCard({super.key, required this.station, this.onTap});
  final Station station;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = station;
    final st = stationStatus(t, s);
    final needYou = s.lockedCount;
    return BmsCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      semanticLabel: '${s.name}, ${s.area}, ${st.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StationGlyphTile(status: st),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: SvcText.strong(16, t.text)),
                    const SizedBox(height: 2),
                    Text(
                      s.area,
                      style: SvcText.s(12, color: t.mute),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StationStatePill(status: st),
            ],
          ),
          const SizedBox(height: 12),
          StationCountStrip(
            counts: [
              StationCount(value: '${s.ready}', label: 'ready', color: stationOk(t)),
              StationCount(value: '${s.charging}', label: 'charging', color: t.info),
              StationCount(value: '$needYou', label: 'need you', color: needYou > 0 ? t.bad : t.text),
              StationCount(value: '${s.swapsToday}', label: 'swaps today'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(stationKitLine(s), style: SvcText.s(12, color: t.mute)),
              ),
              Text('Open station', style: SvcText.strong(12, t.text)),
              const SizedBox(width: 4),
              BmsIcon(BmsIcons.chevron, size: 14, color: t.text, strokeWidth: 2.4),
            ],
          ),
        ],
      ),
    );
  }
}
