import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import 'stock_card.dart';

String _sent(DateTime at, DateTime now) =>
    now.difference(at) < const Duration(minutes: 1) ? 'just now' : SmFormat.relativeDay(at, now);

/// Requests still moving (not received or rejected).
bool isActiveRequest(PackRequest r) => r.stage != TransferStage.received && r.stage != TransferStage.rejected;

/// Step reached on the Requested → Approved → On the way → Received track.
/// 4 when every step is done.
int _current(PackRequest r) => switch (r.stage) {
  TransferStage.requested || TransferStage.rejected => 0,
  TransferStage.approved => 1,
  TransferStage.onTheWay => 2,
  TransferStage.received => 4,
};

/// Stage colour: amber waiting, blue moving, green done, red rejected.
Color _stageColor(BuildContext context, TransferStage s) {
  final sm = context.sm;
  return switch (s) {
    TransferStage.requested => sm.reserved,
    TransferStage.approved || TransferStage.onTheWay => sm.charging,
    TransferStage.received => sm.linkText,
    TransferStage.rejected => sm.fault,
  };
}

/// Pack request / transfer: header, a horizontal 4-step track whose line
/// fills up to the current step, and a "right now" strip for that step.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request, required this.now, required this.onReceive});
  final PackRequest request;
  final DateTime now;
  final VoidCallback onReceive;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    final color = _stageColor(context, r.stage);
    final onTheWay = r.stage == TransferStage.onTheWay;
    final stageIcon = switch (r.stage) {
      TransferStage.requested => BmsIcons.clock,
      TransferStage.approved => SmIcons.shieldCheck,
      TransferStage.onTheWay => BmsIcons.truck,
      TransferStage.received => BmsIcons.check,
      TransferStage.rejected => BmsIcons.close,
    };
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      borderColor: onTheWay ? context.sm.charging.withValues(alpha: 0.45) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            spacing: 12,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: context.smTint(color), borderRadius: BorderRadius.circular(14)),
                child: BmsIcon(stageIcon, size: 21, color: color, strokeWidth: 2.1),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      '${SmFormat.plural(r.quantity, 'pack')} for ${shortStationName(r.stationName)}',
                      style: BmsType.body.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${r.displayId} · sent ${_sent(r.requestedAt, now)}',
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                    ),
                  ],
                ),
              ),
              SmTag(
                label: r.stage.label,
                tone: BmsTone.mute,
                radius: 999,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                background: context.smTint(color),
                foreground: color,
              ),
            ],
          ),
          if (r.stage != TransferStage.rejected) _Track(request: r),
          _NowStrip(request: r, now: now),
          if (onTheWay)
            SmPrimaryButton(
              label: 'Confirm received',
              icon: BmsIcons.scan,
              height: 50,
              radius: 16,
              onPressed: onReceive,
            ),
        ],
      ),
    );
  }
}

/// Four nodes on a line. Done nodes are green with a tick, the current one
/// is lime and pulses, future ones are hollow. The green line grows in.
class _Track extends StatelessWidget {
  const _Track({required this.request});
  final PackRequest request;

  static const _steps = [
    ('Requested', BmsIcons.flag),
    ('Approved', SmIcons.shieldCheck),
    ('On the way', BmsIcons.truck),
    ('Received', BmsIcons.box),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final current = _current(request);
    const node = 30.0;
    final done = current >= _steps.length;
    return Semantics(
      label: done ? 'All steps done' : '${_steps[current].$1}, step ${current + 1} of ${_steps.length}',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (_, c) {
          final cell = c.maxWidth / _steps.length;
          final reach = done ? _steps.length - 1 : current;
          return Column(
            spacing: 8,
            children: [
              SizedBox(
                height: node,
                child: Stack(
                  children: [
                    Positioned(
                      left: cell / 2,
                      right: cell / 2,
                      top: node / 2 - 2,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(color: sm.track, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    if (reach > 0)
                      Positioned(
                        left: cell / 2,
                        width: cell * reach,
                        top: node / 2 - 2,
                        child: GrowX(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(color: sm.ready, borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        for (var i = 0; i < _steps.length; i++)
                          Expanded(
                            child: Center(
                              child: _Node(
                                icon: _steps[i].$2,
                                state: i < current
                                    ? 0
                                    : i == current
                                    ? 1
                                    : 2,
                                size: node,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _steps.length; i++)
                    Expanded(
                      child: Text(
                        _steps[i].$1,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BmsType.caption.copyWith(
                          fontSize: 11,
                          fontWeight: i == current ? FontWeight.w800 : FontWeight.w600,
                          color: i < current
                              ? t.text
                              : i == current
                              ? sm.linkText
                              : t.mute,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.icon, required this.state, required this.size});
  final String icon;

  /// 0 done, 1 current, 2 future.
  final int state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final (bg, fg, border) = switch (state) {
      0 => (sm.ready, t.isDark ? t.onAcc : const Color(0xFFFFFFFF), sm.ready),
      1 => (t.acc, t.onAcc, t.acc),
      _ => (t.surf, t.mute, sm.track),
    };
    final dot = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
      child: BmsIcon(state == 0 ? BmsIcons.check : icon, size: size * 0.48, color: fg, strokeWidth: 2.4),
    );
    return state == 1 ? Pulse(color: sm.linkText.withValues(alpha: 0.5), circle: true, child: dot) : dot;
  }
}

/// What is happening right now, in a soft strip under the track.
class _NowStrip extends StatelessWidget {
  const _NowStrip({required this.request, required this.now});
  final PackRequest request;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final r = request;
    final (icon, title, sub) = switch (r.stage) {
      TransferStage.requested => (
        BmsIcons.clock,
        'Waiting for approval',
        'The Inventory Manager reviews pack requests',
      ),
      TransferStage.approved => (
        SmIcons.shieldCheck,
        'Approved${r.approvedAt == null ? '' : ' · ${SmFormat.dayTime(r.approvedAt!)}'}',
        'Packs are being loaded for dispatch',
      ),
      TransferStage.onTheWay => (
        BmsIcons.truck,
        r.eta == null ? 'On the way' : 'Arriving ${SmFormat.relativeDay(r.eta!, now)}',
        [?r.vehicle, 'tick each pack as it arrives'].join(' · '),
      ),
      TransferStage.received => (
        BmsIcons.check,
        'You confirmed ${r.receivedCount} of ${r.quantity}',
        r.receivedAt == null ? 'Added to station stock' : 'Received ${SmFormat.shortDate(r.receivedAt!)}',
      ),
      TransferStage.rejected => (
        BmsIcons.close,
        'Request rejected',
        r.note.isEmpty ? 'Ask the Inventory Manager for details' : r.note,
      ),
    };
    final color = _stageColor(context, r.stage);
    final ticked = r.stage == TransferStage.onTheWay && r.receivedCount > 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: r.stage == TransferStage.rejected ? context.smTint(sm.fault) : sm.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              BmsIcon(icon, size: 18, color: color, strokeWidth: 2.1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      title,
                      style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      sub,
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (ticked)
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: SmMeter(
                    value: r.receivedCount / r.quantity,
                    color: sm.ready,
                    semanticLabel: '${r.receivedCount} of ${r.quantity} packs ticked',
                  ),
                ),
                Text(
                  '${r.receivedCount} of ${r.quantity} ticked',
                  style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
