import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/presentation/widgets/station_widgets.dart' show popOr;
import '../../domain/trip_plan.dart';
import '../widgets/place_picker_sheet.dart';
import '../widgets/trip_widgets.dart';
import 'trip_map_pick_page.dart';

/// Trip 01 · Plan a trip: from / to, destination list, pack range by riding
/// mode and whether the charge covers the trip. UI only (demo destinations).
class TripPlanPage extends StatefulWidget {
  const TripPlanPage({super.key, this.initial = const TripDraft()});
  final TripDraft initial;

  @override
  State<TripPlanPage> createState() => _TripPlanPageState();
}

class _TripPlanPageState extends State<TripPlanPage> {
  late TripDraft _trip = widget.initial;

  void _back() => popOr(context, () => context.go(Routes.home));

  /// From / To: search or suggestions in a sheet, or a pin on the map.
  Future<void> _edit({required bool start}) async {
    final current = start ? _trip.start : _trip.dest.place;
    final pick = await showPlacePickerSheet(
      context,
      title: start ? 'Choose start' : 'Where to?',
      current: current,
      offerCurrentLocation: start,
    );
    if (!mounted || pick == null) return;
    final place = switch (pick) {
      PickedPlace(:final place) => place,
      PickOnMap() => await context.push<TripPlace>(
        Routes.tripPick,
        extra: TripMapPickArgs(title: start ? 'Set start on map' : 'Set destination on map', initial: current),
      ),
    };
    if (!mounted || place == null) return;
    setState(() => _trip = start ? _trip.withStart(place) : _trip.withDestination(place));
  }

  /// Swap: the destination becomes the start and vice versa.
  void _swap() {
    final oldStart = _trip.start;
    setState(() => _trip = _trip.withStart(_trip.dest.place).withDestination(oldStart));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final trip = _trip;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                children: [
                  FadeUp(
                    child: TripHeader(
                      title: 'Plan a trip',
                      subtitle: 'Check your charge before you ride',
                      onBack: _back,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 1,
                    child: _FromTo(
                      from: trip.fromCurrentLocation ? 'Current location · ${trip.from}' : trip.from,
                      to: trip.dest.name,
                      onFrom: () => _edit(start: true),
                      onTo: () => _edit(start: false),
                      onSwap: _swap,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Kicker('Where to'),
                        const SizedBox(height: 8),
                        RiderCard(
                          radius: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Column(
                            children: [
                              if (trip.custom case final c?)
                                _DestinationRow(dest: c, selected: true, last: false, onTap: () {}),
                              for (final (i, d) in trip.dests.indexed)
                                _DestinationRow(
                                  dest: d,
                                  selected: trip.custom == null && i == trip.destination,
                                  last: i == trip.dests.length - 1,
                                  onTap: () => setState(() => _trip = trip.copyWith(destination: i)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 3,
                    child: _RangeCard(
                      trip: trip,
                      onMode: (m) => setState(() => _trip = trip.copyWith(mode: m)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(step: 4, child: TripVerdict(trip: trip)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: TripPrimaryButton(
                label: 'Check route and stations',
                icon: RiderIcons.arrowRight,
                onTap: () => context.push(Routes.tripRoute, extra: trip),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: t.bg,
    );
  }
}

class _FromTo extends StatelessWidget {
  const _FromTo({required this.from, required this.to, required this.onFrom, required this.onTo, required this.onSwap});
  final String from;
  final String to;
  final VoidCallback onFrom;
  final VoidCallback onTo;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    // Each field is a full-width, left-aligned button that opens the picker.
    Widget field(String label, String value, VoidCallback onTap, {bool rule = false}) => Semantics(
      button: true,
      label: '$label, $value. Change',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey('field-$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        pressedScale: 0.98,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: rule ? Border(bottom: BorderSide(color: t.line)) : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: BmsType.overline.copyWith(color: t.mute, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              BmsIcon(RiderIcons.pencil, size: 14, color: t.mute, strokeWidth: 2.2),
            ],
          ),
        ),
      ),
    );
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: IntrinsicHeight(
        child: Row(
          children: [
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: t.accText, width: 2),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: CustomPaint(size: const Size(2, double.infinity), painter: _DashV(t.line2)),
                      ),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(3)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  field('From', from, onFrom, rule: true),
                  field('To', to, onTo),
                ],
              ),
            ),
            const SizedBox(width: 12),
            RiderSquareButton(
              icon: _swapVertical,
              label: 'Swap start and destination',
              size: 40,
              radius: 12,
              bordered: false,
              background: t.surf2,
              onTap: onSwap,
            ),
          ],
        ),
      ),
    );
  }
}

const _swapVertical = 'M7 4v16M3 8l4-4 4 4M17 20V4M13 16l4 4 4-4';

class _DashV extends CustomPainter {
  _DashV(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var y = 0.0; y < size.height; y += 8) {
      canvas.drawLine(Offset(1, y), Offset(1, (y + 4).clamp(0, size.height)), p);
    }
  }

  @override
  bool shouldRepaint(_DashV old) => old.color != color;
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({required this.dest, required this.selected, required this.last, required this.onTap});
  final TripDestination dest;
  final bool selected;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      selected: selected,
      label: '${dest.name}, ${dest.km} kilometres, ${dest.sub}',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(dest.name),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        pressedScale: 0.98,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected ? t.acc : t.surf2,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: BmsIcon(RiderIcons.pin, size: 16, color: selected ? t.onAcc : t.text, strokeWidth: 2.2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dest.name,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                    ),
                    Text(
                      dest.sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
              Text(
                '${dest.km} km',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RangeCard extends StatelessWidget {
  const _RangeCard({required this.trip, required this.onMode});
  final TripDraft trip;
  final ValueChanged<RideMode> onMode;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              ExcludeSemantics(child: _PackGlyph(soc: trip.soc)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${trip.soc}% · about ${trip.rangeKm} km',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    Text(
                      'Pack ${trip.packId} · health ${trip.healthPct}%',
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RiderSegmented<RideMode>(
            segments: [for (final m in RideMode.values) RiderSegment(m, m.label)],
            value: trip.mode,
            onChanged: onMode,
          ),
        ],
      ),
    );
  }
}

/// Small battery outline filled to [soc].
class _PackGlyph extends StatelessWidget {
  const _PackGlyph({required this.soc});
  final int soc;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      width: 56,
      height: 26,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 50,
            height: 26,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: t.text, width: 2),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: soc.clamp(0, 100) / 100,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
          ),
          Positioned(
            left: 50,
            top: 8,
            child: Container(
              width: 3,
              height: 10,
              decoration: BoxDecoration(
                color: t.text,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
