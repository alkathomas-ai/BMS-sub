import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/batteries.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../domain/fault_types.dart';

/// Horizontal station radio tiles (offline stations disabled).
class StationPicker extends StatelessWidget {
  const StationPicker({super.key, required this.stations, required this.selected, required this.onSelect});
  final List<Station> stations;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 80,
      child: OverflowBox(
        maxWidth: MediaQuery.sizeOf(context).width,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 20, right: 12),
          itemCount: stations.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final s = stations[i];
            final on = s.id == selected;
            final enabled = s.isOnline;
            return Opacity(
              opacity: enabled ? 1 : 0.5,
              child: Semantics(
                selected: on,
                enabled: enabled,
                button: true,
                label: '${s.name}, ${enabled ? s.area : 'Offline'}',
                excludeSemantics: true,
                child: BmsTap(
                  onTap: enabled ? () => onSelect(s.id) : null,
                  radius: 16,
                  color: on ? t.acc : t.surf,
                  border: Border.all(color: on ? t.acc : t.line),
                  padding: const EdgeInsets.all(10),
                  child: SizedBox(
                    width: 76,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        BmsIcon(BmsIcons.pin, size: 16, color: on ? t.onAcc : t.accText, strokeWidth: 1.9),
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.meta.copyWith(color: on ? t.onAcc : t.text, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          enabled ? s.area.split(' · ').first : 'Offline',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.caption.copyWith(fontSize: 11, color: on ? const Color(0xB30A0C0F) : t.mute),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Bay picker card: cabinet toggles + 4×2 bay radio grid with mini batteries.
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
  final int bay;
  final ValueChanged<String> onCabinet;
  final ValueChanged<int> onBay;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bays = station.cabinets.where((c) => c.id == cabinetId).firstOrNull?.bays ?? const <Bay>[];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 8,
            children: [
              for (final c in station.cabinets)
                Semantics(
                  selected: c.id == cabinetId,
                  button: true,
                  label: 'Cabinet ${c.id}',
                  excludeSemantics: true,
                  child: BmsTap(
                    onTap: () => onCabinet(c.id),
                    radius: 12,
                    color: c.id == cabinetId ? t.acc : t.surf,
                    border: Border.all(color: c.id == cabinetId ? t.acc : t.line),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      height: 38,
                      child: Row(
                        spacing: 6,
                        children: [
                          BmsIcon(
                            BmsIcons.cabinet,
                            size: 14,
                            color: c.id == cabinetId ? t.onAcc : t.text,
                            strokeWidth: 1.9,
                          ),
                          Text(
                            c.id,
                            style: BmsType.meta.copyWith(
                              color: c.id == cabinetId ? t.onAcc : t.text,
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
                'Pick the bay',
                style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          for (var row = 0; row < (bays.length / 4).ceil(); row++)
            Row(
              spacing: 6,
              children: [
                for (var i = row * 4; i < row * 4 + 4; i++)
                  Expanded(child: i < bays.length ? _bayButton(t, bays[i]) : const SizedBox.shrink()),
              ],
            ),
        ],
      ),
    );
  }

  Widget _bayButton(BmsTokens t, Bay b) {
    final on = b.number == bay;
    final level = (b.pack?.soc ?? 0) / 100;
    return Semantics(
      selected: on,
      button: true,
      label: 'Bay ${b.number}',
      excludeSemantics: true,
      child: BmsTap(
        onTap: () => onBay(b.number),
        radius: 12,
        color: on ? t.chip : t.bg,
        border: Border.all(color: on ? t.accText : Colors.transparent, width: 1.5),
        child: SizedBox(
          height: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              SmBatteryGlyph(level: level, color: t.hRing, capColor: level > 0 ? t.text : t.line2),
              Text(
                '${b.number}',
                style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft-style choice button (chargers, priorities).
class SoftChoice extends StatelessWidget {
  const SoftChoice({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    required this.label,
    this.height = 56,
  });
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsTap(
        onTap: onTap,
        radius: 16,
        color: selected ? t.chip : t.surf,
        border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
        child: SizedBox(
          height: height,
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// "What’s wrong?" 3-column tile grid.
class FaultTypeGrid extends StatelessWidget {
  const FaultTypeGrid({super.key, required this.types, required this.selected, required this.onSelect});
  final List<FaultType> types;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final rows = <Widget>[];
    for (var r = 0; r < types.length; r += 3) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (var i = r; i < r + 3; i++)
                Expanded(child: i < types.length ? _tile(t, types[i]) : const SizedBox.shrink()),
            ],
          ),
        ),
      );
    }
    return Column(spacing: 8, children: rows);
  }

  Widget _tile(BmsTokens t, FaultType f) {
    final on = f.label == selected;
    return Semantics(
      selected: on,
      button: true,
      label: f.label,
      excludeSemantics: true,
      child: BmsTap(
        onTap: () => onSelect(f.label),
        radius: 18,
        color: on ? t.acc : t.surf,
        border: Border.all(color: on ? t.acc : t.line, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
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
                background: on ? const Color(0x1A0A0C0F) : null,
                foreground: on ? t.onAcc : null,
              ),
              Text(
                f.label,
                textAlign: TextAlign.center,
                style: BmsType.caption.copyWith(color: on ? t.onAcc : t.text, fontWeight: FontWeight.w700, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
