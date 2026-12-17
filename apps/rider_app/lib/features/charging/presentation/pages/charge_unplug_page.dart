import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../domain/charge_spots.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';
import '../widgets/charge_scene.dart';

/// 13g Charge · Unplug: hang the cable back, the session summary and the
/// amount to pay.
class ChargeUnplugPage extends StatelessWidget {
  const ChargeUnplugPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = context.watch<ChargeFlowCubit>().state;
    final session = s.session;
    if (session == null) return const SizedBox.shrink();
    final cost = BmsFormat.inr(session.costInr);
    return ChargeStepPage(
      header: 'Unplug',
      step: 5,
      showBack: false,
      title: 'Charging stopped',
      subtitle: 'Press the button on the plug, pull the cable out and hang it back on ${session.chargerName}.',
      body: [
        ChargeScene(
          plugged: false,
          height: 230,
          semanticLabel: 'SnapGo scooter unplugged, charging cable hanging on ${session.chargerName}',
          topTag: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: RiderColors.lime, borderRadius: BorderRadius.circular(10)),
            child: Text(
              '${session.soc.round()}%',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: RiderColors.ink),
            ),
          ),
          bottomTag: ChargeSceneTag(label: 'Hang the cable back · ${session.chargerName}'),
        ),
        ChargeFactsCard(
          rows: [
            ('Charged', '${session.startSoc.round()}% → ${session.soc.round()}%'),
            ('Time', chargeDuration(session.elapsed)),
            ('Energy', '${session.energyKwh.toStringAsFixed(1)} kWh'),
            ('Rate', session.rateLabel),
            ('Charger', session.where),
          ],
          footer: Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      'To pay',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ),
                  Text(
                    cost,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: t.text),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      bottom: ChargeButton(
        label: 'I’ve unplugged · Pay $cost',
        icon: RiderIcons.arrowRight,
        onPressed: () => ChargeFlowScope.go(context, Routes.chargePay),
      ),
    );
  }
}
