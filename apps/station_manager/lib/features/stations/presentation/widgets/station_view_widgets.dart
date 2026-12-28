import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/station_activity.dart';
import '../cubit/station_detail_cubit.dart';

/// The Bays / Chargers / Bookings / Activity switch under the station header.
class StationViewTabs extends StatelessWidget {
  const StationViewTabs({super.key, required this.value, required this.onChanged, this.bookings = 0});
  final StationView value;
  final ValueChanged<StationView> onChanged;

  /// Reserved bays, shown as a count on the Bookings tab.
  final int bookings;

  @override
  Widget build(BuildContext context) => SmSegmented<StationView>(
    semanticLabel: 'Station views',
    height: 48,
    vertical: true,
    value: value,
    onChanged: onChanged,
    segments: [
      const SmSegment(StationView.bays, 'Bays', icon: BmsIcons.cabinet),
      const SmSegment(StationView.chargers, 'Chargers', icon: SmIcons.plugCharger),
      SmSegment(StationView.bookings, 'Bookings', icon: SmIcons.calendar, count: bookings > 0 ? bookings : null),
      const SmSegment(StationView.activity, 'Activity', icon: SmIcons.history),
    ],
  );
}

/// Chargers view: one card per charger with its connector, state and, while
/// charging, the live session.
class ChargersView extends StatelessWidget {
  const ChargersView({super.key, required this.station, required this.onReportFault});
  final Station station;
  final VoidCallback? onReportFault;

  @override
  Widget build(BuildContext context) {
    if (station.chargers.isEmpty) {
      return const SmCard(
        child: SmEmpty(message: 'No chargers at this station.', icon: SmIcons.plugCharger),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final c in station.chargers) _ChargerCard(charger: c),
        SmSecondaryButton(label: 'Report a charger fault', icon: BmsIcons.alert, onPressed: onReportFault),
      ],
    );
  }
}

class _ChargerCard extends StatelessWidget {
  const _ChargerCard({required this.charger});
  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final c = charger;
    final (color, tone) = switch (c.state) {
      ChargerState.available => (sm.ready, BmsTone.ok),
      ChargerState.charging => (sm.charging, BmsTone.info),
      ChargerState.faulted => (sm.fault, BmsTone.bad),
      ChargerState.offline => (t.mute, BmsTone.mute),
    };
    final s = c.session;
    return SmCard(
      borderColor: c.state == ChargerState.faulted ? sm.fault : null,
      semanticLabel: '${c.name}, ${c.state.label}${s == null ? '' : ', ${s.soc} percent'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              SmIconTile(
                icon: SmIcons.plugCharger,
                size: 44,
                radius: 14,
                iconSize: 22,
                background: c.state == ChargerState.offline ? sm.track : context.smTint(color),
                foreground: color,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.body.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      c.connector,
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                    ),
                  ],
                ),
              ),
              SmTag(label: c.state.label, tone: tone, padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4)),
            ],
          ),
          if (s != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${s.vehicle} · ${s.minutes} min',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                      ),
                    ),
                    Text(
                      '${s.soc}% · ${_kw(s.powerKw)} kW',
                      style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (s.soc / 100).clamp(0, 1),
                    minHeight: 8,
                    backgroundColor: t.surf2,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  static String _kw(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

/// Bookings view: bays held for a rider, with the hold timer. An expired hold
/// can be released.
class BookingsView extends StatelessWidget {
  const BookingsView({super.key, required this.bays, required this.now, required this.onRelease});
  final List<Bay> bays;
  final DateTime now;
  final ValueChanged<Bay> onRelease;

  @override
  Widget build(BuildContext context) {
    if (bays.isEmpty) {
      return const SmCard(
        child: SmEmpty(message: 'No bays are held right now. Reservations show up here.', icon: SmIcons.calendar),
      );
    }
    final sorted = [...bays]..sort((a, b) => (a.holdUntil ?? DateTime(9999)).compareTo(b.holdUntil ?? DateTime(9999)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final b in sorted) _BookingCard(bay: b, now: now, onRelease: () => onRelease(b)),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.bay, required this.now, required this.onRelease});
  final Bay bay;
  final DateTime now;
  final VoidCallback onRelease;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final until = bay.holdUntil;
    final left = until?.difference(now);
    final expired = left != null && left.isNegative;
    final timer = left == null
        ? 'Held · no end time'
        : expired
        ? 'Expired ${_mins(left.abs())} ago'
        : 'Held for ${_mins(left)} more';
    final color = expired ? sm.fault : sm.linkText;
    final pack = bay.pack;
    return SmCard(
      semanticLabel: '${bay.label}, $timer',
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
            child: Text(
              'B${bay.number}',
              style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  bay.label,
                  style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
                if (pack != null)
                  Text(
                    'Pack ${pack.id} · ${pack.soc}%',
                    style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                  ),
                Row(
                  spacing: 4,
                  children: [
                    BmsIcon(SmIcons.clock, size: 13, color: color, strokeWidth: 2.2),
                    Flexible(
                      child: Text(
                        timer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BmsType.caption.copyWith(color: color, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (expired) SmPrimaryButton(label: 'Release', height: 40, expand: false, onPressed: onRelease),
        ],
      ),
    );
  }

  static String _mins(Duration d) => d.inMinutes < 1 ? '<1 min' : '${d.inMinutes} min';
}

/// Activity view: filter chips and a timeline of swaps, faults and commands.
class ActivityView extends StatelessWidget {
  const ActivityView({super.key, required this.filter, required this.events, required this.onFilter});
  final ActivityFilter filter;
  final List<ActivityEvent> events;
  final ValueChanged<ActivityFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ActivityFilter.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final f = ActivityFilter.values[i];
              final on = f == filter;
              return Semantics(
                button: true,
                selected: on,
                label: f.label,
                excludeSemantics: true,
                child: BmsTap(
                  onTap: () => onFilter(f),
                  radius: 999,
                  color: on ? t.acc : t.surf,
                  border: Border.all(color: on ? t.acc : t.line),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      child: Text(
                        f.label,
                        style: BmsType.caption.copyWith(
                          color: on ? t.onAcc : t.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SmCard(
          child: events.isEmpty
              ? const SmEmpty(message: 'Nothing here yet today.', icon: SmIcons.history)
              : Column(
                  children: [
                    for (var i = 0; i < events.length; i++) _EventRow(event: events[i], last: i == events.length - 1),
                  ],
                ),
        ),
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.last});
  final ActivityEvent event;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (bg, fg) = t.tone(event.tone);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: BmsIcon(event.icon, size: 15, color: fg, strokeWidth: 2),
              ),
              if (!last) Expanded(child: Container(width: 2, color: t.line)),
            ],
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 5, bottom: last ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    event.title,
                    style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    event.subtitle,
                    style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
