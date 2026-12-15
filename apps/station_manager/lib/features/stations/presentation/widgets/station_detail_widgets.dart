import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../cubit/station_detail_cubit.dart';

/// "Cabinet 1" for `C1`; other ids are shown as they are.
String cabinetLabel(String id) {
  final m = RegExp(r'^C(\d+)$').firstMatch(id);
  return m == null ? id : 'Cabinet ${m.group(1)}';
}

/// Formats "Online · heartbeat 4 s ago" for the header status row.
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

/// Swaps by hour for the mini chart. The backend has no hourly swap history,
/// so this is DERIVED: a fixed morning-peak shape, jittered deterministically
/// by the station id, scaled so the bars add up to [Station.swapsToday].
List<int> derivedSwapsByHour(Station s, {int bars = 6}) {
  const shape = [3, 8, 10, 6, 4, 7];
  final seed = s.id.codeUnits.fold<int>(0, (a, c) => a + c);
  final weights = [for (var i = 0; i < bars; i++) shape[i % shape.length] + (seed + i * 7) % 3];
  final total = s.swapsToday;
  final sum = weights.fold<int>(0, (a, w) => a + w);
  if (total <= 0 || sum == 0) return List.filled(bars, 0);
  final raw = [for (final w in weights) w * total / sum];
  final out = [for (final r in raw) r.floor()];
  // Hand the rounding remainder to the largest fractions so the sum matches.
  final order = List.generate(bars, (i) => i)..sort((a, b) => (raw[b] - out[b]).compareTo(raw[a] - out[a]));
  var left = total - out.fold<int>(0, (a, v) => a + v);
  for (final i in order) {
    if (left-- <= 0) break;
    out[i]++;
  }
  return out;
}

/// "N bays need attention" card: cabinet tabs with fault badges, a cabinet
/// frame with a 2-column grid of bay cards, and the battery colour key.
class BaysAttentionCard extends StatelessWidget {
  const BaysAttentionCard({
    super.key,
    required this.station,
    required this.cabinet,
    required this.needAttention,
    required this.onCabinet,
    required this.onBay,
  });

  final Station station;
  final Cabinet cabinet;
  final int needAttention;
  final ValueChanged<String> onCabinet;
  final ValueChanged<Bay> onBay;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final bays = cabinet.bays;
    final title = needAttention == 0
        ? 'All bays are fine'
        : needAttention == 1
        ? '1 bay needs attention'
        : '$needAttention bays need attention';
    final faultsIn = {
      for (final c in station.cabinets) c.id: c.bays.where((b) => b.state == BayState.faulted).length,
    };
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              Blink(
                enabled: needAttention > 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: needAttention > 0 ? sm.fault : sm.ready,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              Text('Tap a bay', style: BmsType.caption.copyWith(color: t.mute, fontSize: 12)),
            ],
          ),
          if (station.cabinets.length > 1)
            SmSegmented<String>(
              semanticLabel: 'Cabinets',
              value: cabinet.id,
              onChanged: onCabinet,
              badgeAt: (id) => faultsIn[id] ?? 0,
              segments: [
                for (final c in station.cabinets) SmSegment(c.id, cabinetLabel(c.id), icon: BmsIcons.cabinet),
              ],
            ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: sm.track,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20), bottom: Radius.circular(12)),
            ),
            child: bays.isEmpty
                ? const SmEmpty(message: 'No bays in this cabinet.', icon: BmsIcons.cabinet)
                : Column(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < bays.length; i += 2)
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: BayCard(bay: bays[i], onTap: () => onBay(bays[i])),
                            ),
                            Expanded(
                              child: i + 1 < bays.length
                                  ? BayCard(bay: bays[i + 1], onTap: () => onBay(bays[i + 1]))
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                    ],
                  ),
          ),
          const SmBatteryKey(center: true),
        ],
      ),
    );
  }
}

/// Bay card: upright battery, "Bay n", charge (amber under 50%), temperature
/// (red over 45 °C) and a status tag. Faulted bays pulse red.
class BayCard extends StatelessWidget {
  const BayCard({super.key, required this.bay, required this.onTap});
  final Bay bay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final b = bay;
    final status = SmPackStatus.ofBay(b.state);
    final color = status.color(sm);
    final faulted = b.state == BayState.faulted;
    final empty = b.state == BayState.empty || b.pack == null;
    final pack = b.pack;
    final soc = pack?.soc;
    final hot = (pack?.tempC ?? 0) > kBayHotC;
    final tagBg = switch (b.state) {
      BayState.empty => sm.track,
      _ => context.smTint(color),
    };
    final tagFg = switch (b.state) {
      BayState.empty => t.mute,
      BayState.ready => sm.linkText,
      _ => color,
    };
    final semantics = [
      'Bay ${b.number}',
      b.state.label,
      if (soc != null) '$soc percent',
      if (pack != null) '${pack.tempC.round()} degrees',
      if (b.lockedOut) 'locked',
    ].join(', ');
    return Pulse(
      enabled: faulted,
      color: sm.fault,
      radius: 16,
      child: Semantics(
        button: true,
        label: semantics,
        excludeSemantics: true,
        child: BmsTap(
          onTap: onTap,
          radius: 16,
          color: t.surf,
          border: Border.all(color: faulted ? sm.fault : t.line, width: faulted ? 1.5 : 1),
          padding: const EdgeInsets.all(10),
          child: Row(
            spacing: 10,
            children: [
              SmBattery.upright(status: status, level: soc),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            spacing: 4,
                            children: [
                              Flexible(
                                child: Text(
                                  'Bay ${b.number}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (b.lockedOut) BmsIcon(BmsIcons.lock, size: 12, color: t.mute, strokeWidth: 2.2),
                            ],
                          ),
                        ),
                        Text(
                          empty || soc == null ? '—' : '$soc%',
                          style: BmsType.caption.copyWith(
                            color: soc != null && soc < 50 && !empty ? sm.reserved : t.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      pack == null ? 'No pack' : '${pack.tempC.round()} °C',
                      style: BmsType.caption.copyWith(
                        color: hot ? sm.fault : t.mute,
                        fontSize: 11,
                        fontWeight: hot ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    SmTag(
                      label: b.state.label,
                      tone: BmsTone.mute,
                      fontSize: 10,
                      radius: 6,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      background: tagBg,
                      foreground: tagFg,
                    ),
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

/// Packs ring: ready / charging / reserved / fault packs in the bays.
class PacksCard extends StatelessWidget {
  const PacksCard({super.key, required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final s = station;
    final reserved = s.countBays(BayState.reserved);
    final packs = s.bays.where((b) => b.pack != null && b.state != BayState.empty).length;
    Widget line(Color c, String text) => Row(
      spacing: 5,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
          ),
        ),
      ],
    );
    return SmCard(
      radius: 22,
      child: Row(
        spacing: 10,
        children: [
          SmRing(
            size: 64,
            thickness: 8,
            slices: [
              SmSlice(s.ready, sm.ready),
              SmSlice(s.charging, sm.charging),
              SmSlice(reserved, sm.reserved),
              SmSlice(s.faulted, sm.fault),
            ],
            semanticLabel:
                '$packs packs: ${s.ready} ready, ${s.charging} charging, $reserved reserved, ${s.faulted} fault',
            center: SmRingCenter('$packs', '', fontSize: 18),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  'Packs',
                  style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
                line(sm.ready, '${s.ready} ready'),
                line(sm.charging, '${s.charging} charging'),
                if (reserved > 0) line(sm.reserved, '$reserved reserved'),
                line(sm.fault, '${s.faulted} fault'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Swaps today with a mini bars chart by hour; opens the swap log.
class SwapsMiniCard extends StatelessWidget {
  const SwapsMiniCard({super.key, required this.station, required this.onTap});
  final Station station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    // Widened to List<num>: SmBars reduces with math.max, which throws on a reified List<int>.
    final values = derivedSwapsByHour(station);
    return SmCard(
      radius: 22,
      onTap: onTap,
      semanticLabel: 'Swaps today, ${station.swapsToday}. Open the swap log',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Swaps',
                  style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${station.swapsToday}',
                style: BmsType.title.copyWith(color: t.text, fontSize: 20, height: 1),
              ),
            ],
          ),
          SmBars(values: <num>[...values], height: 34, gap: 4),
          Text('Today, by hour', style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
        ],
      ),
    );
  }
}

/// "Open jobs here" card: title, asset · WO id, progress bar and who is on it.
class OpenJobCard extends StatelessWidget {
  const OpenJobCard({super.key, required this.workOrder, required this.serviceManager, required this.onTap});
  final WorkOrder workOrder;

  /// Full name of the Service Manager (for "Vikram (Service manager) …").
  final String serviceManager;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final w = workOrder;
    final escalated = w.status == WorkOrderStatus.escalated;
    final asset = switch (w.asset.kind) {
      AssetKind.bay when w.asset.cabinetId != null => '${cabinetLabel(w.asset.cabinetId!)} · Bay ${w.asset.bayNumber}',
      _ => w.asset.shortLabel,
    };
    final (who, person) = _who(w);
    final icon = BmsIcons.byKey[FaultCatalog.iconFor(w.title)] ?? BmsIcons.wrench;
    return SmCard(
      onTap: onTap,
      borderColor: escalated ? sm.fault : null,
      semanticLabel: '${w.title}, $asset, ${w.id}. ${WoProgress.of(workOrder: w).semantics}. $who',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              SmIconTile(
                icon: icon,
                size: 38,
                radius: 12,
                iconSize: 18,
                background: context.smTint(sm.fault),
                foreground: sm.fault,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      w.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '$asset · ${w.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (escalated)
                SmTag(
                  label: 'Escalated',
                  tone: BmsTone.mute,
                  radius: 8,
                  background: context.smTint(sm.fault),
                  foreground: sm.fault,
                )
              else
                BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
            ],
          ),
          SmWoProgressBar(progress: WoProgress.of(workOrder: w)),
          Row(
            spacing: 8,
            children: [
              SmAvatar(SmRoles.initials(person), size: 26, fontSize: 10),
              Expanded(
                child: Text(
                  who,
                  style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Who is on the job, with their role, and whose avatar to show.
  (String, String) _who(WorkOrder w) {
    final mgr = SmRoles.withRole(serviceManager, SmRoles.serviceManager);
    final name = w.assigneeName;
    final eng = name == null ? null : SmRoles.withRole(name, SmRoles.engineer);
    if (eng == null) {
      return switch (w.status) {
        WorkOrderStatus.escalated => ('$mgr escalated it', serviceManager),
        WorkOrderStatus.resolved => ('$mgr is verifying the fix', serviceManager),
        _ => ('Waiting for $mgr to assign an engineer', serviceManager),
      };
    }
    final eta = w.etaMinutes == null ? '' : ' · ${w.etaMinutes} min away';
    return switch (w.status) {
      WorkOrderStatus.unassigned => ('Waiting for $mgr to assign an engineer', serviceManager),
      WorkOrderStatus.assigned => ('$eng is assigned · not accepted yet', name!),
      WorkOrderStatus.accepted => ('$eng accepted the job', name!),
      WorkOrderStatus.enRoute => ('$eng is on the way$eta', name!),
      WorkOrderStatus.onSite => ('$eng is on site', name!),
      WorkOrderStatus.repairing => ('$eng is repairing', name!),
      WorkOrderStatus.onHold => ('$eng paused the job${w.holdReason == null ? '' : ' · ${w.holdReason}'}', name!),
      WorkOrderStatus.reopened => ('$eng is back on it', name!),
      WorkOrderStatus.escalated => (
        '$mgr escalated it${w.escalationReason == null ? '' : ' · ${w.escalationReason}'}',
        serviceManager,
      ),
      WorkOrderStatus.resolved => ('$mgr is verifying the fix', serviceManager),
      WorkOrderStatus.closed => ('Fixed · waiting for you to confirm', name!),
      WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => (w.status.label, name!),
    };
  }
}

/// Charger status tile.
class ChargerTile extends StatelessWidget {
  const ChargerTile({super.key, required this.charger});
  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final c = charger;
    final color = switch (c.state) {
      ChargerState.available => sm.ready,
      ChargerState.charging => sm.charging,
      ChargerState.faulted => sm.fault,
      ChargerState.offline => t.mute,
    };
    final session = c.session;
    final sub = session == null ? c.state.label : '${c.state.label} · ${session.soc}%';
    return Semantics(
      label: '${c.name}, $sub',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.state == ChargerState.faulted ? sm.fault : t.line),
        ),
        child: Row(
          spacing: 10,
          children: [
            SmIconTile(
              icon: BmsIcons.plug,
              size: 36,
              radius: 12,
              iconSize: 18,
              background: c.state == ChargerState.offline ? sm.track : context.smTint(color),
              foreground: color,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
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
