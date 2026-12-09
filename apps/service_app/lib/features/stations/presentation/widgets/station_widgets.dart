import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';
import '../cubit/stations_cubit.dart';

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

/// SM 09 station row: tone tile, name/area, 8 bay bars, tag chip.
class StationRow extends StatelessWidget {
  const StationRow({super.key, required this.station, this.onTap});
  final Station station;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = station;
    final locked = s.lockedCount;
    final empty = s.emptyCount;
    final (tag, tone) = !s.isOnline
        ? ('Offline', BmsTone.warn)
        : locked > 0
        ? ('$locked locked', BmsTone.bad)
        : empty > 0
        ? ('$empty empty', BmsTone.mute)
        : ('All live', BmsTone.ok);
    final bays = s.bays.take(8).toList();
    return BmsCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      semanticLabel: '${s.name}, ${s.area}, $tag',
      child: Row(
        children: [
          BmsIconTile(icon: BmsIcons.pin, tone: tone, size: 40, radius: 13, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: SvcText.strong(15, t.text)),
                Text(s.area, style: SvcText.s(12, color: t.mute)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final (i, b) in bays.indexed) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: s.isLocked(b) ? t.bad : (b.state == BayState.empty ? t.line2 : t.hRing),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SvcStatusChip(label: tag, tone: tone),
        ],
      ),
    );
  }
}
