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
import '../widgets/trip_widgets.dart';

/// Trip 03 · Trip ready: the held pack, the legs with charge at each point,
/// trip options, share and Start ride. UI only (no hold or ride is created).
class TripReadyPage extends StatefulWidget {
  const TripReadyPage({super.key, this.trip = const TripDraft(), this.now});
  final TripDraft trip;

  /// Start time for the timeline; defaults to now.
  final DateTime? now;

  @override
  State<TripReadyPage> createState() => _TripReadyPageState();
}

class _TripReadyPageState extends State<TripReadyPage> {
  final _options = [true, true, false];

  void _back() => popOr(context, () => context.go(Routes.trip));

  String _time(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final trip = widget.trip;
    final stop = trip.selectedStop;
    final now = widget.now ?? DateTime.now();
    final swap = !trip.coversTrip;
    final swapAt = now.add(Duration(minutes: trip.minutesTo(stop.km)));
    final arriveAt = now.add(Duration(minutes: trip.dest.minutes + (swap ? 3 : 0)));
    final legs = [
      _Leg(
        name: trip.from,
        sub: 'Start now · ${_time(now)}',
        value: '${trip.soc}%',
        kind: _LegKind.start,
      ),
      if (swap)
        _Leg(
          name: 'Swap at ${stop.name}',
          sub: 'km ${stop.km} · about ${_time(swapAt)} · 3 min swap',
          value: '${trip.leftAt(stop)}% → 100%',
          kind: _LegKind.swap,
        ),
      _Leg(
        name: trip.dest.name,
        sub: 'km ${trip.dest.km} · arrive about ${_time(arriveAt)}',
        value: '${swap ? trip.arriveAfterSwapAt(stop) : trip.arrivePct}%',
        kind: _LegKind.end,
      ),
    ];
    final options = [
      ('Remind me before the swap', swap ? '5 km before ${stop.short}' : 'Only when a swap is needed'),
      ('Re-plan if a station goes offline', 'Finds the next station with packs'),
      ('Share live trip', 'Send your location to a contact'),
    ];
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                children: [
                  FadeUp(
                    child: TripHeader(
                      title: 'Trip ready',
                      subtitle: '${trip.dest.name} · ${trip.dest.km} km · ${swap ? '1 swap' : 'no swap'}',
                      onBack: _back,
                      trailing: const _DoneBadge(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (swap) ...[
                    FadeUp(step: 1, child: _HeldPack(stop: stop)),
                    const SizedBox(height: 14),
                  ],
                  FadeUp(
                    step: 2,
                    child: RiderCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Column(
                        children: [
                          for (final (i, l) in legs.indexed) _LegRow(leg: l, last: i == legs.length - 1),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 3,
                    child: RiderCard(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: Column(
                        children: [
                          for (final (i, (title, sub)) in options.indexed)
                            BmsSwitchRow(
                              title: title,
                              subtitle: sub,
                              value: _options[i],
                              onChanged: (v) => setState(() => _options[i] = v),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  RiderSquareButton(
                    icon: _share,
                    label: 'Share trip',
                    size: 56,
                    radius: 18,
                    iconSize: 20,
                    strokeWidth: 2,
                    onTap: () => showBmsToast(context, 'Trip sharing is coming soon'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TripPrimaryButton(
                      label: 'Start ride',
                      icon: RiderIcons.navigate,
                      onTap: () {
                        showBmsToast(
                          context,
                          swap
                              ? 'Ride started · we’ll remind you before ${stop.short}'
                              : 'Ride started · enjoy the ride',
                        );
                        context.go(Routes.home);
                      },
                    ),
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

const _share = 'M4 12v7a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-7M16 6l-4-4-4 4M12 2v13';

class _DoneBadge extends StatelessWidget {
  const _DoneBadge();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final badge = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: BmsIcon(RiderIcons.check, size: 18, color: t.onAcc, strokeWidth: 2.8),
    );
    if (reduceMotion(context)) return badge;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.scale(scale: 0.5 + 0.5 * v, child: child),
      ),
      child: badge,
    );
  }
}

class _HeldPack extends StatelessWidget {
  const _HeldPack({required this.stop});
  final TripStop stop;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 24,
      shadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Kicker('Pack held for you')),
              RiderPill(
                label: 'Held 45 min',
                background: t.accText.withValues(alpha: 0.10),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: RiderFilledIcon.bolt(size: 20, color: t.onAcc),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    Text(
                      'Bay 3 · Pack PK-2219 · 100%',
                      style: TextStyle(fontSize: 13, color: t.mute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'The hold starts when you begin the ride and covers your ride time to ${stop.short}.',
            style: TextStyle(fontSize: 12, color: t.mute),
          ),
        ],
      ),
    );
  }
}

enum _LegKind { start, swap, end }

class _Leg {
  const _Leg({required this.name, required this.sub, required this.value, required this.kind});
  final String name;
  final String sub;
  final String value;
  final _LegKind kind;
}

class _LegRow extends StatelessWidget {
  const _LegRow({required this.leg, required this.last});
  final _Leg leg;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (fill, ring, radius) = switch (leg.kind) {
      _LegKind.start => (t.surf, t.text, 7.0),
      _LegKind.swap => (t.acc, t.accText, 7.0),
      _LegKind.end => (t.text, t.text, 4.0),
    };
    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 16,
              child: Column(
                children: [
                  const SizedBox(height: 3),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(color: ring, width: 2),
                    ),
                  ),
                  Expanded(
                    child: Container(width: 2, color: last ? Colors.transparent : t.accText),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            leg.name,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          leg.value,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: leg.kind == _LegKind.swap ? t.accText : t.text,
                          ),
                        ),
                      ],
                    ),
                    Text(leg.sub, style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
