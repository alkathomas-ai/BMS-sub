import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/trip_models.dart';
import '../cubit/trip_cubit.dart';
import '../widgets/trip_flow_scope.dart';

/// Plan a trip: where to, riding mode and whether the charge covers it.
class TripPlanPage extends StatelessWidget {
  const TripPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<TripCubit>();
    final s = context.watch<TripCubit>().state;
    final plan = s.plan!;
    final pack = s.pack!;
    return TripBackScope(
      onBack: () => TripFlowScope.back(context, null),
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
                          RiderBackButton(onTap: () => TripFlowScope.back(context, null)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    'Plan a trip',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                ),
                                Text(
                                  'Check your charge before you ride',
                                  style: TextStyle(fontSize: 12, color: t.mute),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(step: 1, child: _FromTo(destination: s.destination)),
                    const SizedBox(height: 16),
                    const FadeUp(step: 2, child: Kicker('Where to')),
                    const SizedBox(height: 8),
                    FadeUp(
                      step: 2,
                      child: RiderCard(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Column(
                          children: [
                            for (var i = 0; i < tripDestinations.length; i++)
                              _DestinationRow(
                                destination: tripDestinations[i],
                                selected: i == s.destinationIndex,
                                last: i == tripDestinations.length - 1,
                                onTap: () => cubit.pickDestination(i),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(
                      step: 3,
                      child: RiderCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            Row(
                              spacing: 12,
                              children: [
                                _BatteryGlyph(soc: pack.soc),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${pack.soc}% · about ${plan.range} km',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                                      ),
                                      Text(
                                        'Pack ${pack.id} · health ${pack.healthPct}%',
                                        style: TextStyle(fontSize: 12, color: t.mute),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            RiderSegmented<int>(
                              semanticLabel: 'Riding mode',
                              track: t.surf2,
                              value: s.modeIndex,
                              onChanged: cubit.pickMode,
                              segments: [for (final m in RideMode.values) RiderSegment(m.index, m.label)],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(step: 4, child: _Verdict(plan: plan)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: BmsButton(
                  label: 'Check route and stations',
                  trailingIcon: RiderIcons.arrowRight,
                  height: 56,
                  radius: 18,
                  onPressed: () => context.go(Routes.tripRoute),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FromTo extends StatelessWidget {
  const _FromTo({required this.destination});
  final TripDestination destination;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget field(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            label.toUpperCase(),
            style: BmsType.overline.copyWith(color: t.mute, fontWeight: FontWeight.w600),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
          ),
        ],
      ),
    );
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        spacing: 12,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.accText, width: 2),
                ),
              ),
              Container(width: 2, height: 36, margin: const EdgeInsets.symmetric(vertical: 4), color: t.line2),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(3)),
              ),
            ],
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field('From', 'Current location · Town Hall, Ernakulam'),
                Divider(height: 1, color: t.line),
                field('To', destination.name),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({required this.destination, required this.selected, required this.last, required this.onTap});
  final TripDestination destination;
  final bool selected;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      selected: selected,
      label: '${destination.name}, ${destination.km} kilometres',
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: selected ? t.acc : t.surf2, borderRadius: BorderRadius.circular(11)),
                alignment: Alignment.center,
                child: BmsIcon(RiderIcons.pinSimple, size: 16, color: selected ? t.onAcc : t.text, strokeWidth: 2.2),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                    ),
                    Text(destination.sub, style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
              Text(
                '${destination.km} km',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BatteryGlyph extends StatelessWidget {
  const _BatteryGlyph({required this.soc});
  final int soc;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ExcludeSemantics(
      child: SizedBox(
        width: 54,
        height: 26,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: t.text, width: 2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (soc / 100).clamp(0.04, 1),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ),
            Container(
              width: 3,
              height: 10,
              margin: const EdgeInsets.only(left: 1),
              decoration: BoxDecoration(
                color: t.line2,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({required this.plan});
  final TripPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final ok = plan.covered;
    final fg = ok ? t.accText : t.warn;
    final (title, sub) = ok
        ? ('Your charge covers this trip', 'You will arrive with about ${plan.arriveWithoutSwapPct}% left.')
        : (
            'You need 1 swap on the way',
            '${plan.destination.km} km trip · your charge covers ${plan.range} km.',
          );
    return Semantics(
      container: true,
      label: '$title. $sub',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: ok ? t.chip : t.warnBg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: BmsIcon(
                ok ? RiderIcons.check : RiderIcons.alertMark,
                size: 16,
                color: ok ? t.onAcc : RiderColors.ink,
                strokeWidth: 2.6,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: fg),
                  ),
                  Text(sub, style: TextStyle(fontSize: 12, color: t.mute)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
