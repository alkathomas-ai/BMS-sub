import 'dart:async';

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/domain/station_models.dart';

/// Asks where to charge: detects the rider's location, then lists stations
/// with chargers (best first, pre-selected). Returns the chosen station id,
/// or null when dismissed.
///
/// Location detection is UI only for now: it shows the detecting state for
/// [detectFor] and then a fixed demo position. Real GPS plugs in at
/// `_ChargeStationSheetState._detect`.
Future<String?> showChargeStationSheet(
  BuildContext context, {
  required List<RiderStation> stations,
  String? initialId,
  Duration detectFor = const Duration(milliseconds: 1400),
}) => showRiderSheet<String>(
  context,
  maxHeightFactor: 0.88,
  builder: (_) => ChargeStationSheet(stations: stations, initialId: initialId, detectFor: detectFor),
);

class ChargeStationSheet extends StatefulWidget {
  const ChargeStationSheet({
    super.key,
    required this.stations,
    this.initialId,
    this.detectFor = const Duration(milliseconds: 1400),
  });

  final List<RiderStation> stations;
  final String? initialId;
  final Duration detectFor;

  @override
  State<ChargeStationSheet> createState() => _ChargeStationSheetState();
}

class _ChargeStationSheetState extends State<ChargeStationSheet> {
  bool _detecting = true;
  Timer? _timer;
  String? _selected;

  /// Stations that have chargers: free ones first (best, then nearest), busy last.
  late final List<RiderStation> _options =
      [
        for (final s in widget.stations)
          if (s.chargers.isNotEmpty) s,
      ]..sort((a, b) {
        int rank(RiderStation s) => s.chargersFree == 0 ? 2 : (s.isBest ? 0 : 1);
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : a.distanceKm.compareTo(b.distanceKm);
      });

  @override
  void initState() {
    super.initState();
    _detect();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _detect() {
    _timer?.cancel();
    setState(() => _detecting = true);
    _timer = Timer(widget.detectFor, () {
      if (!mounted) return;
      setState(() {
        _detecting = false;
        final free = _options.where((s) => s.chargersFree > 0);
        _selected ??= free.where((s) => s.id == widget.initialId).firstOrNull?.id ?? free.firstOrNull?.id;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final selected = _options.where((s) => s.id == _selected).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Charge your scooter',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
            ),
          ),
          const SizedBox(height: 2),
          Text('Pick a station with a free charger', style: TextStyle(fontSize: 13, color: t.mute)),
          const SizedBox(height: 14),
          _LocationCard(detecting: _detecting, onRefresh: _detecting ? null : _detect),
          const SizedBox(height: 14),
          Kicker(_detecting ? 'Finding chargers near you' : 'Chargers near you'),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: BmsMotion.medium,
            child: _detecting
                ? const Column(
                    key: ValueKey('loading'),
                    children: [
                      BmsSkeleton(height: 64, radius: 18),
                      SizedBox(height: 8),
                      BmsSkeleton(height: 64, radius: 18),
                      SizedBox(height: 8),
                      BmsSkeleton(height: 64, radius: 18),
                    ],
                  )
                : Column(
                    key: const ValueKey('list'),
                    children: [
                      for (final (i, s) in _options.indexed) ...[
                        if (i > 0) const SizedBox(height: 8),
                        FadeUp(
                          step: i,
                          dy: 10,
                          child: _StationOption(
                            station: s,
                            selected: s.id == _selected,
                            onTap: s.chargersFree == 0 ? null : () => setState(() => _selected = s.id),
                          ),
                        ),
                      ],
                      if (_options.isEmpty) const BmsEmptyState(title: 'No chargers nearby', icon: RiderIcons.plug),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          BmsButton(
            label: selected == null ? 'Start charging' : 'Start charging at ${selected.name}',
            trailingIcon: RiderIcons.arrowRight,
            height: 56,
            radius: 18,
            onPressed: selected == null || _detecting ? null : () => Navigator.of(context).pop(selected.id),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.detecting, required this.onRefresh});
  final bool detecting;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      liveRegion: true,
      label: detecting ? 'Detecting your location' : 'Location found, near Town Hall, Kochi',
      excludeSemantics: true,
      child: RiderCard(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (detecting) PulseHalo(size: 40, color: t.acc.withValues(alpha: 0.55)),
                  AnimatedContainer(
                    duration: BmsMotion.medium,
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: detecting ? t.surf2 : t.acc, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: BmsIcon(
                      RiderIcons.crosshair,
                      size: 16,
                      color: detecting ? t.text : t.onAcc,
                      strokeWidth: 2.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedSwitcher(
                duration: BmsMotion.medium,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, ?current],
                ),
                child: Column(
                  key: ValueKey(detecting),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detecting ? 'Detecting your location…' : 'Near Town Hall, Kochi',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                    ),
                    Text(
                      detecting ? 'Using GPS and nearby networks' : 'Location found · accurate to 25 m',
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
            ),
            if (detecting)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: t.accText),
                ),
              )
            else
              TextButton(
                onPressed: onRefresh,
                style: TextButton.styleFrom(foregroundColor: t.accText),
                child: const Text('Refresh', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }
}

class _StationOption extends StatelessWidget {
  const _StationOption({required this.station, required this.selected, required this.onTap});
  final RiderStation station;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = station;
    final busy = s.chargersFree == 0;
    final fast = s.chargers.any((c) => c.fast);
    final availability = busy ? 'All chargers busy' : '${s.chargersFree} free';
    final sub = '${s.distanceLabel}${fast ? ' · fast charging' : ''}';
    return Semantics(
      button: true,
      enabled: !busy,
      selected: selected,
      label: '${s.name}${s.isBest ? ', best' : ''}, $sub, $availability',
      excludeSemantics: true,
      child: Opacity(
        opacity: busy ? 0.55 : 1,
        child: BmsTap(
          key: ValueKey(s.id),
          onTap: onTap,
          radius: 18,
          color: t.surf,
          border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? t.acc : (s.hasSwap ? t.surf2 : RiderColors.amber.withValues(alpha: 0.25)),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: BmsIcon(RiderIcons.plug, size: 17, color: selected ? t.onAcc : t.text, strokeWidth: 2.2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            s.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                          ),
                        ),
                        if (s.isBest) ...[
                          const SizedBox(width: 6),
                          const RiderPill(
                            label: 'BEST',
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                availability,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: busy ? t.warn : t.accText,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: BmsMotion.fast,
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? t.accText : Colors.transparent,
                  border: Border.all(color: selected ? t.accText : t.line2, width: 2),
                ),
                alignment: Alignment.center,
                child: selected ? BmsIcon(RiderIcons.check, size: 12, color: t.surf, strokeWidth: 3) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
