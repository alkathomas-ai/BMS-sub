import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/fault_types.dart';

/// Above this pack temperature the status strip turns red.
const hotPackC = 45.0;

/// Numbered card for one step of the form ("1 Where is it?").
class ReportStepCard extends StatelessWidget {
  const ReportStepCard({
    super.key,
    required this.number,
    required this.title,
    required this.done,
    required this.child,
    this.trailing,
  });

  final int number;
  final String title;
  final bool done;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 8,
            children: [
              AnimatedContainer(
                duration: BmsMotion.fast,
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: done ? sm.ready : sm.track, shape: BoxShape.circle),
                child: done
                    ? const BmsIcon(BmsIcons.check, size: 13, color: Color(0xFFFFFFFF), strokeWidth: 3)
                    : Text(
                        '$number',
                        style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w800),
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
              ?trailing,
            ],
          ),
          child,
        ],
      ),
    );
  }
}

/// Three-part progress (Where · What · Photo or note); a part turns green
/// when its step is complete.
class ReportProgress extends StatelessWidget {
  const ReportProgress({super.key, required this.steps});

  /// Label and done flag per step.
  final List<(String, bool)> steps;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final done = steps.where((s) => s.$2).length;
    return Semantics(
      label: '$done of ${steps.length} steps done',
      excludeSemantics: true,
      child: Row(
        spacing: 6,
        children: [
          for (final (label, ok) in steps)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  AnimatedContainer(
                    duration: BmsMotion.fast,
                    height: 6,
                    decoration: BoxDecoration(
                      color: ok ? sm.ready : sm.track,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BmsType.caption.copyWith(
                      color: ok ? sm.linkText : t.mute,
                      fontSize: 12,
                      fontWeight: ok ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Station radio buttons, four to a row (offline stations disabled).
class StationPicker extends StatelessWidget {
  const StationPicker({super.key, required this.stations, required this.selected, required this.onSelect});
  final List<Station> stations;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var r = 0; r < stations.length; r += 4) {
      rows.add(
        Row(
          spacing: 6,
          children: [
            for (var i = r; i < r + 4; i++)
              Expanded(child: i < stations.length ? _station(context, stations[i]) : const SizedBox.shrink()),
          ],
        ),
      );
    }
    return Semantics(
      label: 'Station',
      container: true,
      child: Column(spacing: 6, children: rows),
    );
  }

  Widget _station(BuildContext context, Station s) {
    final t = context.bms;
    final sm = context.sm;
    final on = s.id == selected;
    final enabled = s.isOnline;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Semantics(
        selected: on,
        enabled: enabled,
        button: true,
        inMutuallyExclusiveGroup: true,
        label: '${s.name}, ${enabled ? s.area : 'Offline'}',
        excludeSemantics: true,
        child: BmsTap(
          onTap: enabled ? () => onSelect(s.id) : null,
          radius: 14,
          color: on ? context.smTint(t.acc) : t.surf,
          border: Border.all(color: on ? sm.linkText : t.line, width: on ? 1.5 : 1),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            spacing: 2,
            children: [
              Text(
                s.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
              ),
              Text(
                enabled ? s.area.split(' · ').first : 'Offline',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BmsType.caption.copyWith(fontSize: 11, color: on ? sm.linkText : t.mute),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cabinet tabs, a 4-column grid of bays drawn as batteries, and a status
/// strip for the picked bay.
class BayPicker extends StatelessWidget {
  const BayPicker({
    super.key,
    required this.station,
    required this.cabinetId,
    required this.bay,
    required this.onCabinet,
    required this.onBay,
  });

  final Station station;
  final String cabinetId;
  final int? bay;
  final ValueChanged<String> onCabinet;
  final ValueChanged<int> onBay;

  @override
  Widget build(BuildContext context) {
    final bays = station.cabinets.where((c) => c.id == cabinetId).firstOrNull?.bays ?? const <Bay>[];
    final picked = bays.where((b) => b.number == bay).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (station.cabinets.length > 1)
          SmSegmented<String>(
            semanticLabel: 'Cabinet',
            value: cabinetId,
            onChanged: onCabinet,
            badgeAt: (id) => station.cabinets
                .where((c) => c.id == id)
                .expand((c) => c.bays)
                .where((b) => b.state == BayState.faulted)
                .length,
            segments: [
              for (final c in station.cabinets)
                SmSegment(c.id, 'Cabinet ${c.id.replaceFirst(RegExp('^C'), '')}', icon: BmsIcons.cabinet),
            ],
          ),
        Semantics(
          label: 'Bay',
          container: true,
          child: Column(
            spacing: 6,
            children: [
              for (var row = 0; row < (bays.length / 4).ceil(); row++)
                Row(
                  spacing: 6,
                  children: [
                    for (var i = row * 4; i < row * 4 + 4; i++)
                      Expanded(child: i < bays.length ? _bayButton(context, bays[i]) : const SizedBox.shrink()),
                  ],
                ),
            ],
          ),
        ),
        if (picked != null) BayStatusStrip(bay: picked),
      ],
    );
  }

  Widget _bayButton(BuildContext context, Bay b) {
    final t = context.bms;
    final sm = context.sm;
    final on = b.number == bay;
    final status = SmPackStatus.ofBay(b.state);
    return Semantics(
      selected: on,
      button: true,
      inMutuallyExclusiveGroup: true,
      label: 'Bay ${b.number}, ${status.label}${b.lockedOut ? ', locked' : ''}',
      excludeSemantics: true,
      child: BmsTap(
        onTap: () => onBay(b.number),
        radius: 14,
        color: on ? context.smTint(t.acc) : sm.soft,
        border: Border.all(color: on ? sm.linkText : Colors.transparent, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          spacing: 6,
          children: [
            // The picked bay shows the lock it gets when the report is sent.
            SmBattery.upright(status: status, level: b.pack?.soc, mini: true, locked: b.lockedOut || on),
            Text(
              'Bay ${b.number}',
              style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Bay 4 · Fault · 72% · 61 °C · too hot" — red when faulted or hot.
class BayStatusStrip extends StatelessWidget {
  const BayStatusStrip({super.key, required this.bay});
  final Bay bay;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final p = bay.pack;
    final hot = (p?.tempC ?? 0) > hotPackC;
    final bad = bay.state == BayState.faulted || hot;
    final status = SmPackStatus.ofBay(bay.state);
    final info = p == null
        ? 'no pack inside'
        : '${p.soc}% · ${p.tempC.toStringAsFixed(p.tempC % 1 == 0 ? 0 : 1)} °C${hot ? ' · too hot' : ''}';
    final fg = bad ? sm.fault : t.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bad ? context.smTint(sm.fault) : sm.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 8,
        children: [
          BmsIcon(bad ? BmsIcons.alert : BmsIcons.check, size: 15, color: bad ? sm.fault : sm.ready, strokeWidth: 2.2),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Bay ${bay.number} · ${status.label}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' · $info'),
                ],
              ),
              style: BmsType.caption.copyWith(color: fg, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Charger choice buttons.
class ChargerPicker extends StatelessWidget {
  const ChargerPicker({super.key, required this.chargers, required this.selected, required this.onSelect});
  final List<Charger> chargers;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    return Row(
      spacing: 8,
      children: [
        for (final c in chargers)
          Expanded(
            child: Semantics(
              selected: c.id == selected,
              button: true,
              inMutuallyExclusiveGroup: true,
              label: c.name,
              excludeSemantics: true,
              child: BmsTap(
                onTap: () => onSelect(c.id),
                radius: 14,
                color: c.id == selected ? context.smTint(t.acc) : t.surf,
                border: Border.all(color: c.id == selected ? sm.linkText : t.line, width: 1.5),
                child: SizedBox(
                  height: 52,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      BmsIcon(BmsIcons.plug, size: 18, color: t.text, strokeWidth: 1.9),
                      Flexible(
                        child: Text(
                          c.name,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "What’s wrong?" 3-column icon tile grid (selected tile is lime).
class FaultTypeGrid extends StatelessWidget {
  const FaultTypeGrid({super.key, required this.types, required this.selected, required this.onSelect});
  final List<FaultType> types;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var r = 0; r < types.length; r += 3) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (var i = r; i < r + 3; i++)
                Expanded(child: i < types.length ? _tile(context, types[i]) : const SizedBox.shrink()),
            ],
          ),
        ),
      );
    }
    return Semantics(
      label: 'Fault type',
      container: true,
      child: Column(spacing: 8, children: rows),
    );
  }

  Widget _tile(BuildContext context, FaultType f) {
    final t = context.bms;
    final sm = context.sm;
    final on = f.label == selected;
    return Semantics(
      selected: on,
      button: true,
      inMutuallyExclusiveGroup: true,
      label: f.label,
      excludeSemantics: true,
      child: BmsTap(
        onTap: () => onSelect(f.label),
        radius: 18,
        color: on ? context.smTint(t.acc) : t.surf,
        border: Border.all(color: on ? sm.linkText : t.line, width: on ? 1.5 : 1),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            SmIconTile(
              icon: f.icon,
              tone: f.tone,
              size: 38,
              radius: 12,
              iconSize: 20,
              background: on ? t.acc : null,
              foreground: on ? t.onAcc : null,
            ),
            Text(
              f.label,
              textAlign: TextAlign.center,
              style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w700, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}
