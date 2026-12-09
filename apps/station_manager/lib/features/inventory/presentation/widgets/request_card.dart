import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';

/// Stage chip / tile: (icon, tone).
(String, BmsTone) stageStyle(TransferStage s) => switch (s) {
  TransferStage.requested => (BmsIcons.flag, BmsTone.warn),
  TransferStage.approved => (BmsIcons.check, BmsTone.info),
  TransferStage.onTheWay => (BmsIcons.truck, BmsTone.info),
  TransferStage.received => (BmsIcons.check, BmsTone.ok),
  TransferStage.rejected => (BmsIcons.close, BmsTone.bad),
};

String _sent(DateTime at, DateTime now) =>
    now.difference(at) < const Duration(minutes: 1) ? 'just now' : SmFormat.relativeDay(at, now);

/// Pack request / transfer card with a 4-step tracker.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request, required this.now, required this.onReceive});
  final PackRequest request;
  final DateTime now;
  final VoidCallback onReceive;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    final (icon, tone) = stageStyle(r.stage);
    return SmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              SmIconTile(icon: icon, tone: tone, size: 44, radius: 14, iconSize: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      '${r.displayId} · ${SmFormat.plural(r.quantity, 'pack')}',
                      style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'For ${r.stationName} · sent ${_sent(r.requestedAt, now)}',
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              SmTag(label: r.stage.label, tone: tone, radius: 8),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
            child: _Stepper(request: r, now: now),
          ),
          if (r.stage == TransferStage.onTheWay)
            SmPrimaryButton.compact(label: 'Confirm received', icon: BmsIcons.scan, onPressed: onReceive),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.request, required this.now});
  final PackRequest request;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    final current = switch (r.stage) {
      TransferStage.requested || TransferStage.rejected => 0,
      TransferStage.approved => 1,
      TransferStage.onTheWay => 2,
      TransferStage.received => 3,
    };
    final steps = [
      (
        'Requested',
        BmsIcons.flag,
        'You · ${_sent(r.requestedAt, now)}${r.stage == TransferStage.requested ? ' · waiting for the Inventory Manager' : ''}',
      ),
      (
        'Approved',
        BmsIcons.check,
        r.approvedAt == null ? 'Waiting' : 'Inventory Manager · ${SmFormat.dayTime(r.approvedAt!)}',
      ),
      (
        'On the way',
        BmsIcons.truck,
        r.vehicle == null
            ? 'Waiting'
            : [
                r.vehicle!,
                if (r.eta != null && r.stage == TransferStage.onTheWay) 'ETA ${SmFormat.relativeDay(r.eta!, now)}',
              ].join(' · '),
      ),
      (
        'Received',
        BmsIcons.box,
        r.stage == TransferStage.received
            ? 'You confirmed ${r.receivedCount} of ${r.quantity}${r.receivedAt == null ? '' : ' · ${SmFormat.shortDate(r.receivedAt!)}'}'
            : r.receivedCount > 0
            ? '${r.receivedCount} of ${r.quantity} ticked'
            : 'Waiting',
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Column(
                  children: [
                    _Node(
                      state: i < current ? 0 : (i == current ? 1 : 2),
                      icon: steps[i].$2,
                      pulse: i == current && i < 3,
                    ),
                    Expanded(
                      child: Container(
                        width: 2,
                        constraints: const BoxConstraints(minHeight: 6),
                        color: i == steps.length - 1 ? Colors.transparent : (i < current ? t.hRing : t.line2),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(
                          steps[i].$1,
                          style: BmsType.meta.copyWith(
                            color: i > current ? t.mute : t.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          steps[i].$3,
                          style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.state, required this.icon, required this.pulse});

  /// 0 done, 1 current, 2 future.
  final int state;
  final String icon;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final node = Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (state) {
          0 => t.hRing,
          1 => t.acc,
          _ => t.surf,
        },
        border: Border.all(
          width: 2,
          color: switch (state) {
            0 => t.hRing,
            1 => t.accText,
            _ => t.line2,
          },
        ),
      ),
      child: state == 2 ? null : BmsIcon(state == 0 ? BmsIcons.check : icon, size: 11, color: t.onAcc, strokeWidth: 3),
    );
    return Pulse(enabled: pulse, color: t.accText, circle: true, child: node);
  }
}
