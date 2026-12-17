import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../charging/presentation/widgets/charge_map.dart';
import '../../domain/trip_models.dart';
import '../cubit/trip_cubit.dart';
import '../widgets/trip_flow_scope.dart';

/// The route on a Google map, the charge along it and the swap stations on
/// the way.
class TripRoutePage extends StatelessWidget {
  const TripRoutePage({super.key});

  static const _mapHeight = 330.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<TripCubit>();
    final s = context.watch<TripCubit>().state;
    final plan = s.plan!;
    final dest = s.destination;
    final stops = plan.stops;
    final chosen = s.stop;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    void back() => TripFlowScope.back(context, Routes.trip);
    return TripBackScope(
      onBack: back,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _mapHeight,
              child: ChargeMap(
                semanticLabel: 'Route from your location to ${dest.name}',
                padding: EdgeInsets.only(top: top + 60, bottom: 50),
                route: dest.path(),
                pins: [
                  for (var i = 0; i < stops.length; i++)
                    ChargeMapPin(
                      id: 'stop-$i',
                      position: stops[i].stop.position,
                      label: stops[i].stop.short,
                      available: stops[i].stop.packs > 0,
                      selected: plan.covered ? false : i == s.stopIndex,
                      onTap: plan.covered ? null : () => cubit.pickStop(i),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              top: top + 10,
              child: RiderBackButton(onTap: back),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: _mapHeight - 30,
              bottom: 0,
              child: FadeUp(
                child: Container(
                  decoration: BoxDecoration(
                    color: t.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: const [BoxShadow(color: Color(0x2E000000), offset: Offset(0, -12), blurRadius: 30)],
                  ),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20, 18, 20, 96 + bottom),
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    '${dest.km} km · ${dest.duration}',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                ),
                                Text(
                                  'Town Hall → ${dest.name} · ${s.mode.label} mode',
                                  style: TextStyle(fontSize: 12, color: t.mute),
                                ),
                              ],
                            ),
                          ),
                          RiderPill(
                            label: plan.covered ? 'No swap needed' : '1 swap needed',
                            background: plan.covered ? t.chip : t.warnBg,
                            foreground: plan.covered ? t.accText : t.warn,
                            weight: FontWeight.w700,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ChargeBar(plan: plan, stop: chosen),
                      const SizedBox(height: 14),
                      Kicker(plan.covered ? 'Optional swap stations' : 'Swap stations on the way'),
                      const SizedBox(height: 8),
                      for (var i = 0; i < stops.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _StopCard(
                          plan: stops[i],
                          selected: !plan.covered && i == s.stopIndex,
                          onTap: plan.covered ? null : () => cubit.pickStop(i),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 16 + bottom,
              child: BmsButton(
                label: chosen == null ? 'Start ride' : 'Hold a pack at ${chosen.stop.short}',
                icon: chosen == null ? RiderIcons.navigate : RiderIcons.bookmark,
                height: 56,
                radius: 18,
                onPressed: () {
                  if (chosen != null) cubit.hold();
                  context.go(Routes.tripReady);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChargeBar extends StatelessWidget {
  const _ChargeBar({required this.plan, required this.stop});
  final TripPlan plan;
  final TripStopPlan? stop;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final km = stop?.stop.km ?? plan.destination.km;
    final frac = (km / plan.destination.km).clamp(0.02, 0.98);
    final arrive = stop?.arrivePct ?? plan.arriveWithoutSwapPct;
    final low = arrive < 15;
    final mid = stop == null ? 'Direct' : '${stop!.stop.short} · ${stop!.leftPct}% left';
    return RiderCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        spacing: 8,
        children: [
          SizedBox(
            height: 10,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(5)),
                  ),
                  Container(
                    width: box.maxWidth * frac,
                    decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(5)),
                  ),
                  if (stop != null)
                    Positioned(
                      left: box.maxWidth * frac - 2,
                      top: -5,
                      child: Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Leave ${plan.soc}%', style: TextStyle(fontSize: 12, color: t.mute)),
              Text(mid, style: TextStyle(fontSize: 12, color: t.mute)),
              Text(
                'Arrive $arrive%',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: low ? t.warn : t.accText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.plan, required this.selected, required this.onTap});
  final TripStopPlan plan;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final stop = plan.stop;
    final (tag, tagColor) = plan.best
        ? ('Best stop', t.accText)
        : (plan.lowOnArrival ? ('Low on arrival', t.warn) : ('Possible', t.mute));
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '${stop.name}, km ${stop.km}, ${stop.packs} charged packs, $tag, arrive ${plan.arrivePct} percent',
      excludeSemantics: true,
      child: BmsTap(
        onTap: onTap,
        radius: 18,
        color: t.surf,
        border: Border.all(color: selected ? t.accText : t.line, width: selected ? 1.5 : 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: selected ? t.acc : t.surf2, borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: RiderFilledIcon.bolt(size: 15, color: selected ? t.onAcc : t.text),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                  ),
                  Text(
                    'km ${stop.km} · ${stop.packs} charged packs · ${stop.detour}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: t.mute),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tag,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tagColor),
                ),
                Text('arrive ${plan.arrivePct}%', style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
