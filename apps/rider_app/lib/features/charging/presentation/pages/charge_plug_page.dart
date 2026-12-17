import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/charging_models.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';
import '../widgets/charge_scene.dart';

/// 13e Charge · Plug in: plug the cable in, the connection check, then
/// "Start charging".
class ChargePlugPage extends StatelessWidget {
  const ChargePlugPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final session = s.session;
    if (session == null) return const SizedBox.shrink();
    final ok = session.status != ChargingStatus.unlocked;
    final power =
        '${session.powerKw == session.powerKw.roundToDouble() ? session.powerKw.round() : session.powerKw} kW';
    return ChargeStepPage(
      header: 'Plug in',
      step: 3,
      title: ok ? 'Connected · ready to charge' : 'Plug the cable into your scooter',
      subtitle: ok
          ? 'Charging starts at $power. You can leave the scooter here.'
          : 'Push the ${session.connector} plug in until it clicks. The charger light turns green.',
      body: [
        ChargeScene(
          plugged: ok,
          semanticLabel: ok
              ? 'SnapGo scooter plugged into ${session.chargerName} with a ${session.connector} cable'
              : 'SnapGo scooter next to ${session.chargerName}, waiting for the cable',
          bottomTag: ChargeSceneTag(
            label: ok ? 'Connected · $power' : 'Waiting for the plug',
            dot: ok ? RiderColors.lime : RiderColors.amber,
          ),
        ),
        _Checks(
          rows: [
            ('${session.chargerName} unlocked', session.startedAt == null ? 'now' : BmsFormat.hm(session.startedAt!)),
            ('Cable plugged into scooter', ok ? session.connector : 'waiting'),
            ('Connection check', ok ? 'OK · $power' : '—'),
            ('Battery ready to charge', ok ? '${session.soc.round()}% now' : '—'),
          ],
          done: ok ? 4 : 1,
        ),
      ],
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (ok)
            ChargeButton(
              label: 'Start charging',
              icon: RiderIcons.bolt,
              loading: s.busy,
              onPressed: () async {
                if (await cubit.startCharging() && context.mounted) {
                  ChargeFlowScope.go(context, Routes.chargeSession, commit: true);
                }
              },
            )
          else
            ChargeButton(label: 'I’ve plugged in', loading: s.busy, onPressed: cubit.plugIn),
          ChargeGhostButton(
            label: 'Cable stuck or not fitting?',
            onPressed: () => context.go(Routes.support),
          ),
        ],
      ),
    );
  }
}

/// Connection checklist: [done] rows ticked, the next one current.
class _Checks extends StatelessWidget {
  const _Checks({required this.rows, required this.done});
  final List<(String, String)> rows;
  final int done;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (final (i, (label, value)) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    _Mark(done: i < done, current: i == done),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: i == done ? FontWeight.w700 : FontWeight.w500,
                          color: i <= done ? t.text : t.mute,
                        ),
                      ),
                    ),
                    Text(value, style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.done, required this.current});
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: done ? 'Done' : (current ? 'In progress' : 'Pending'),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: done ? RiderColors.lime : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: done ? RiderColors.lime : (current ? t.accText : t.surf2), width: 1.5),
        ),
        child: Center(
          child: done
              ? const BmsIcon(RiderIcons.check, size: 14, color: RiderColors.ink, strokeWidth: 2.8)
              : current
              ? Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: t.accText, shape: BoxShape.circle),
                )
              : null,
        ),
      ),
    );
  }
}
