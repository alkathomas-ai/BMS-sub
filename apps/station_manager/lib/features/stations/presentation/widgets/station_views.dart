import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_timeline.dart';
import '../../domain/station_activity.dart';
import 'bay_tile.dart';

/// Bays view: C1/C2 toggles, cabinet frame with 8 bay tiles, legend.
class BaysView extends StatelessWidget {
  const BaysView({
    super.key,
    required this.station,
    required this.cabinet,
    required this.onCabinet,
    required this.onBay,
  });
  final Station station;
  final Cabinet cabinet;
  final ValueChanged<String> onCabinet;
  final ValueChanged<Bay> onBay;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bays = cabinet.bays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            for (final c in station.cabinets)
              Semantics(
                selected: c.id == cabinet.id,
                button: true,
                label: 'Cabinet ${c.id}',
                excludeSemantics: true,
                child: BmsTap(
                  onTap: () => onCabinet(c.id),
                  radius: 12,
                  color: c.id == cabinet.id ? t.acc : t.surf,
                  border: Border.all(color: c.id == cabinet.id ? t.acc : t.line),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        BmsIcon(BmsIcons.cabinet, size: 15, color: c.id == cabinet.id ? t.onAcc : t.text),
                        Text(
                          c.id,
                          style: BmsType.meta.copyWith(
                            color: c.id == cabinet.id ? t.onAcc : t.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const Spacer(),
            Text(
              'Tap a bay',
              style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.surf2,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24), bottom: Radius.circular(12)),
          ),
          child: Column(
            spacing: 8,
            children: [
              for (var i = 0; i < bays.length; i += 2)
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: BayTile(bay: bays[i], onTap: () => onBay(bays[i])),
                    ),
                    Expanded(
                      child: i + 1 < bays.length
                          ? BayTile(bay: bays[i + 1], onTap: () => onBay(bays[i + 1]))
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const BayLegend(),
      ],
    );
  }
}

/// Chargers view.
class ChargersView extends StatelessWidget {
  const ChargersView({super.key, required this.chargers, required this.onReport});
  final List<Charger> chargers;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (chargers.isEmpty) const SmEmpty(message: 'No chargers at this station.', icon: BmsIcons.plug),
        for (final c in chargers)
          SmCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    SmIconTile(icon: BmsIcons.plug, tone: _tone(c.state), size: 44, radius: 14, iconSize: 22),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            c.name,
                            style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            c.connector,
                            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    SmTag(
                      label: c.state.label,
                      tone: _tone(c.state),
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      radius: 9,
                    ),
                  ],
                ),
                if (c.session != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${c.session!.vehicle} · ${c.session!.minutes} min',
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        '${c.session!.soc}% · ${c.session!.powerKw} kW',
                        style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      height: 8,
                      color: t.surf2,
                      child: GrowX(
                        child: Blink(
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (c.session!.soc / 100).clamp(0, 1),
                            child: Container(color: t.info),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        SmSecondaryButton(label: 'Report a charger fault', icon: BmsIcons.alert, iconSize: 18, onPressed: onReport),
      ],
    );
  }

  BmsTone _tone(ChargerState s) => switch (s) {
    ChargerState.charging => BmsTone.info,
    ChargerState.available => BmsTone.ok,
    ChargerState.faulted => BmsTone.bad,
    ChargerState.offline => BmsTone.mute,
  };
}

/// Bookings view: bays held for riders; expired holds can be released.
class BookingsView extends StatelessWidget {
  const BookingsView({super.key, required this.bays, required this.now, required this.onRelease, this.enabled = true});
  final List<Bay> bays;
  final DateTime now;
  final ValueChanged<Bay> onRelease;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    if (bays.isEmpty) return const SmEmpty(message: 'No bays are held for riders right now.', icon: BmsIcons.cal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final b in bays)
          Builder(
            builder: (context) {
              final until = b.holdUntil;
              final expired = until != null && !until.isAfter(now);
              final timer = until == null
                  ? 'Held'
                  : expired
                  ? 'Expired ${now.difference(until).inMinutes.clamp(1, 999)} min ago'
                  : 'Held for ${until.difference(now).inMinutes.clamp(1, 999)} min more';
              final pack = b.pack;
              return SmCard(
                child: Row(
                  spacing: 12,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
                      child: BmsIcon(BmsIcons.user, size: 20, color: t.text, strokeWidth: 1.9),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(
                            'Rider booking',
                            style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            [b.label, if (pack != null) pack.id, if (pack != null) '${pack.soc}%'].join(' · '),
                            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                          ),
                          Row(
                            spacing: 4,
                            children: [
                              BmsIcon(BmsIcons.clock, size: 13, color: expired ? t.bad : t.accText, strokeWidth: 2.2),
                              Text(
                                timer,
                                style: BmsType.caption.copyWith(
                                  color: expired ? t.bad : t.accText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (expired)
                      SmPrimaryButton(
                        label: 'Release',
                        height: 40,
                        radius: 12,
                        expand: false,
                        onPressed: enabled ? () => onRelease(b) : null,
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Activity view: filter pills + timeline.
class ActivityView extends StatelessWidget {
  const ActivityView({super.key, required this.items, required this.filter, required this.onFilter});
  final List<ActivityItem> items;
  final ActivityKind? filter;
  final ValueChanged<ActivityKind?> onFilter;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      SmPillRow<ActivityKind?>(
        height: 36,
        value: filter,
        onChanged: onFilter,
        items: const [
          (null, 'All', null),
          (ActivityKind.swaps, 'Swaps', null),
          (ActivityKind.faults, 'Faults', null),
          (ActivityKind.commands, 'Commands', null),
        ],
      ),
      SmCard(
        child: items.isEmpty
            ? const SmEmpty(message: 'Nothing here yet', icon: BmsIcons.history)
            : SmTimeline(
                items: [
                  for (final a in items) SmTimelineItem(title: a.title, subtitle: a.sub, icon: a.icon, tone: a.tone),
                ],
              ),
      ),
    ],
  );
}

/// Formats "heartbeat 4 s ago" for the header status row.
String heartbeatLabel(Station s, DateTime now) {
  final hb = s.lastHeartbeatAt;
  if (hb == null) return s.isOnline ? 'Online' : 'Offline';
  final d = now.difference(hb);
  final ago = d.inSeconds < 60 ? '${d.inSeconds.clamp(1, 59)} s ago' : BmsFormat.ago(hb, now);
  return switch (s.mode) {
    StationMode.online => 'Online · heartbeat $ago',
    StationMode.maintenance => 'Maintenance · heartbeat $ago',
    StationMode.offline => 'Offline · last seen $ago',
  };
}
