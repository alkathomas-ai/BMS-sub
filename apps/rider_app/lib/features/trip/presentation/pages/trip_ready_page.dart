import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/trip_models.dart';
import '../cubit/trip_cubit.dart';
import '../widgets/trip_flow_scope.dart';

/// Trip ready: the held pack, the legs of the trip, reminders, and Start
/// ride (opens turn-by-turn directions in Google Maps).
class TripReadyPage extends StatelessWidget {
  const TripReadyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<TripCubit>();
    final s = context.watch<TripCubit>().state;
    final dest = s.destination;
    final stop = s.held ? s.stop : null;
    final soc = s.pack!.soc;
    final waypoints = [?stop?.stop.position];
    void back() => TripFlowScope.back(context, Routes.tripRoute);
    return TripBackScope(
      onBack: back,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  children: [
                    FadeUp(
                      child: Row(
                        children: [
                          RiderBackButton(onTap: back),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    'Trip ready',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                ),
                                Text(
                                  '${dest.name} · ${dest.km} km · ${stop == null ? 'no swap' : '1 swap'}',
                                  style: TextStyle(fontSize: 12, color: t.mute),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: BmsIcon(RiderIcons.check, size: 18, color: t.onAcc, strokeWidth: 2.8),
                          ),
                        ],
                      ),
                    ),
                    if (stop != null) ...[
                      const SizedBox(height: 14),
                      FadeUp(step: 1, child: _HoldCard(stop: stop.stop)),
                    ],
                    const SizedBox(height: 14),
                    FadeUp(
                      step: 2,
                      child: RiderCard(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Column(
                          children: [
                            _Leg(
                              name: 'Town Hall, Ernakulam',
                              sub: 'Start now',
                              pct: '$soc%',
                              kind: _LegKind.start,
                            ),
                            if (stop != null)
                              _Leg(
                                name: 'Swap at ${stop.stop.name}',
                                sub: 'km ${stop.stop.km} · 3 min swap',
                                pct: '${stop.leftPct}% → 100%',
                                kind: _LegKind.swap,
                              ),
                            _Leg(
                              name: dest.name,
                              sub: 'km ${dest.km} · ${dest.duration}',
                              pct: '${stop?.arrivePct ?? s.plan!.arriveWithoutSwapPct}%',
                              kind: _LegKind.end,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(
                      step: 3,
                      child: RiderCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Column(
                          children: [
                            if (stop != null)
                              _Toggle(
                                label: 'Remind me before the swap',
                                sub: '5 km before ${stop.stop.short}',
                                on: s.remindBeforeSwap,
                                onTap: () => cubit.toggle(TripToggle.remind),
                              ),
                            _Toggle(
                              label: 'Re-plan if a station goes offline',
                              sub: 'Finds the next station with packs',
                              on: s.replanOffline,
                              onTap: () => cubit.toggle(TripToggle.replan),
                            ),
                            _Toggle(
                              label: 'Share live trip',
                              sub: 'Send your location to a contact',
                              on: s.shareLive,
                              last: true,
                              onTap: () => cubit.toggle(TripToggle.share),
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
                  spacing: 10,
                  children: [
                    RiderSquareButton(
                      icon: RiderIcons.arrowUp,
                      label: 'Share trip',
                      size: 56,
                      radius: 18,
                      iconSize: 20,
                      onTap: () async {
                        final link = BmsDirections.uri(destination: dest.position, waypoints: waypoints);
                        await Clipboard.setData(ClipboardData(text: link.toString()));
                        if (context.mounted) showBmsToast(context, 'Trip link copied');
                      },
                    ),
                    Expanded(
                      child: BmsButton(
                        label: 'Start ride',
                        trailingIcon: RiderIcons.navigate,
                        height: 56,
                        radius: 18,
                        onPressed: () async {
                          final opened = await BmsDirections.open(destination: dest.position, waypoints: waypoints);
                          if (!context.mounted) return;
                          if (!opened) showBmsToast(context, 'Couldn’t open Google Maps');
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
      ),
    );
  }
}

class _HoldCard extends StatelessWidget {
  const _HoldCard({required this.stop});
  final TripStop stop;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 24,
      shadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Kicker('Pack held for you'),
              RiderPill(
                label: 'Held 45 min',
                weight: FontWeight.w700,
                padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              ),
            ],
          ),
          Row(
            spacing: 12,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: RiderFilledIcon.bolt(size: 20, color: t.onAcc),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    Text('${stop.packs} charged packs ready', style: TextStyle(fontSize: 13, color: t.mute)),
                  ],
                ),
              ),
            ],
          ),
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

class _Leg extends StatelessWidget {
  const _Leg({required this.name, required this.sub, required this.pct, required this.kind});
  final String name;
  final String sub;
  final String pct;
  final _LegKind kind;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final last = kind == _LegKind.end;
    final accent = kind == _LegKind.swap;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 16,
              child: Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      color: accent ? t.acc : (last ? t.surf2 : t.surf),
                      borderRadius: BorderRadius.circular(last ? 4 : 7),
                      border: Border.all(color: accent ? t.acc : t.text, width: 2),
                    ),
                  ),
                  if (!last)
                    Expanded(
                      child: Container(width: 2, constraints: const BoxConstraints(minHeight: 14), color: t.acc),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        pct,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accent ? t.accText : t.text),
                      ),
                    ],
                  ),
                  Text(sub, style: TextStyle(fontSize: 12, color: t.mute)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.sub, required this.on, required this.onTap, this.last = false});
  final String label;
  final String sub;
  final bool on;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      toggled: on,
      label: '$label. $sub',
      excludeSemantics: true,
      onTap: onTap,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
                    ),
                    Text(sub, style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 46,
                height: 28,
                decoration: BoxDecoration(color: on ? t.acc : t.line2, borderRadius: BorderRadius.circular(14)),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 250),
                  alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(color: t.surf, shape: BoxShape.circle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
