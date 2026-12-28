import 'dart:math' as math;

import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';

/// v2 live engineer card: 64px progress ring with initials, status tag, title, sub.
class WoEngineerStatusCard extends StatelessWidget {
  const WoEngineerStatusCard({
    super.key,
    required this.initials,
    required this.tag,
    required this.title,
    required this.sub,
    required this.progress,
    this.warn = false,
  });
  final String initials;
  final String tag;
  final String title;
  final String sub;

  /// 0..1 ring fill.
  final double progress;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = warn ? t.warn : t.accText;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CustomPaint(
              painter: _RingPainter(progress: progress, track: t.info.withValues(alpha: 0.17), color: c),
              child: Center(
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
                  child: Text(
                    initials,
                    style: SvcText.s(14, color: t.text, weight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvcDot(color: c, size: 7),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        tag,
                        style: SvcText.s(12, color: c, weight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(title, style: SvcText.strong(17, t.text)),
                const SizedBox(height: 3),
                Text(sub, style: SvcText.s(12, color: t.mute)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track, required this.color});
  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 28);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(6)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    paintBmsArc(
      canvas,
      rect,
      start: -math.pi / 2,
      sweep: math.pi * 2 * progress.clamp(0.02, 1.0),
      color: color,
      stroke: bmsThin(6),
      knob: true,
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.progress != progress || o.color != color || o.track != track;
}

/// "Your next step:" strip with SM avatar on an accent tint.
class WoNextStepStrip extends StatelessWidget {
  const WoNextStepStrip({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: t.accText.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
            child: Text(
              'SM',
              style: SvcText.s(10, color: t.onAcc, weight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Your next step: ',
                    style: SvcText.s(13, color: t.text, weight: FontWeight.w800, height: 1.3),
                  ),
                  TextSpan(text: text),
                ],
              ),
              style: SvcText.s(13, color: t.text, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// Engineer photos strip (count from the resolution).
class WoPhotosCard extends StatelessWidget {
  const WoPhotosCard({super.key, required this.title, required this.meta, required this.labels});
  final String title;
  final String meta;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: SvcText.strong(14, t.text))),
              Text(
                meta,
                style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (i, l) in labels.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 64,
                    decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BmsIcon(BmsIcons.camera, size: 18, color: t.mute),
                        const SizedBox(height: 4),
                        Text(
                          l,
                          style: SvcText.s(11, color: t.text, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// v2 "Verify" banner shown when the engineer marked the job fixed.
class WoFixedBanner extends StatelessWidget {
  const WoFixedBanner({super.key, required this.title, required this.sub, required this.onVerify});
  final String title;
  final String sub;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      label: 'Verify and close',
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onVerify,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.all(color: t.accText, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                child: Center(child: BmsIcon(BmsIcons.check, size: 18, color: t.onAcc, strokeWidth: 3)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: SvcText.strong(14, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: SvcText.s(12, color: t.mute),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  'Verify',
                  style: SvcText.s(13, color: t.onAcc, weight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Message-the-engineer sheet (v2): header, conversation, quick replies, input.
/// Messages typed here are shown locally and handed to [onSend] (the page
/// copies the engineer's number; there is no chat backend for work orders).
Future<void> showWoMessageSheet(
  BuildContext context, {
  required String engineerName,
  required String subtitle,
  required ValueChanged<String> onSend,
}) => showSvcSheet<void>(
  context,
  builder: (_) => _MessageSheet(engineerName: engineerName, subtitle: subtitle, onSend: onSend),
);

class _MessageSheet extends StatefulWidget {
  const _MessageSheet({required this.engineerName, required this.subtitle, required this.onSend});
  final String engineerName;
  final String subtitle;
  final ValueChanged<String> onSend;

  @override
  State<_MessageSheet> createState() => _MessageSheetState();
}

class _MessageSheetState extends State<_MessageSheet> {
  final _c = TextEditingController();
  final _sent = <String>[];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _send(String text) {
    final v = text.trim();
    if (v.isEmpty) return;
    setState(() => _sent.add(v));
    _c.clear();
    widget.onSend(v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final name = widget.engineerName;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SvcAvatar(initials: SvcFormat.initials(name), size: 40, highlighted: true, fontSize: 13),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: SvcText.strong(16, t.text)),
                  Text(widget.subtitle, style: SvcText.s(12, color: t.mute)),
                ],
              ),
            ),
            BmsIconButton(icon: BmsIcons.close, semanticLabel: 'Close', onPressed: () => Navigator.pop(context)),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_sent.isEmpty)
                Text(
                  'No messages yet. Send ${SvcFormat.first(name)} a quick note.',
                  style: SvcText.s(13, color: t.mute),
                ),
              for (final (i, m) in _sent.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFC8F560),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(14),
                        topRight: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(m, style: SvcText.s(13, color: const Color(0xFF0A0C0F), height: 1.35)),
                        Text('now', style: SvcText.s(10, color: const Color(0xB30A0C0F))),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final q in const ['How long?', 'Send a photo', 'Call me'])
              BmsPressable(
                onTap: () => _send(q),
                borderRadius: BorderRadius.circular(999),
                decoration: BoxDecoration(
                  color: t.surf,
                  border: Border.all(color: t.line),
                ),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  child: Text(q, style: SvcText.strong(12, t.text)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
                child: TextField(
                  key: const Key('wo-message-field'),
                  controller: _c,
                  style: SvcText.s(14, color: t.text),
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Message ${SvcFormat.first(name)}…',
                    hintStyle: SvcText.s(14, color: t.mute),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'Send',
              excludeSemantics: true,
              child: BmsPressable(
                onTap: () => _send(_c.text),
                borderRadius: BorderRadius.circular(16),
                decoration: BoxDecoration(color: t.acc),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(child: BmsIcon('M4 12l16-8-6 16-2-6z', size: 18, color: t.onAcc, strokeWidth: 2.4)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One tile in the escalate sheet's reason grid.
class WoEscalateReason {
  const WoEscalateReason(this.label, this.sub, this.icon, this.tone);
  final String label;
  final String sub;
  final String icon;
  final BmsTone tone;
}

const woEscalateReasons = [
  WoEscalateReason('Needs a part', 'Not in van or warehouse', BmsIcons.box, BmsTone.warn),
  WoEscalateReason(
    'Safety risk',
    'Fire, smoke or damage',
    'M12 9v4M12 17h.01M10.3 3.9L2 18a2 2 0 0 0 1.7 3h16.6a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z',
    BmsTone.bad,
  ),
  WoEscalateReason('Engineer stuck', 'Fix needs more skill', BmsIcons.user, BmsTone.ok),
  WoEscalateReason(
    'Over time limit',
    'Past the target',
    'M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z',
    BmsTone.mute,
  ),
];

/// Reasons for escalating from Verify and close.
const woVerifyEscalateReasons = [
  WoEscalateReason('Fix didn’t hold', 'Bay heating up again', BmsIcons.temp, BmsTone.bad),
  WoEscalateReason(
    'Safety risk',
    'Fire, smoke or damage',
    'M12 9v4M12 17h.01M10.3 3.9L2 18a2 2 0 0 0 1.7 3h16.6a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z',
    BmsTone.bad,
  ),
  WoEscalateReason('Repeat fault', 'Same bay failed before', BmsIcons.cycle, BmsTone.warn),
  WoEscalateReason('Needs vendor', 'OEM or warranty call', BmsIcons.box, BmsTone.mute),
];

/// v2 "Escalate WO-xxxx" sheet. Returns the reason text for the escalation
/// (reason label plus the optional note), or null when dismissed.
Future<String?> showWoEscalateSheet(
  BuildContext context,
  WorkOrder wo, {
  List<WoEscalateReason> reasons = woEscalateReasons,
  String? packId,
}) => showSvcSheet<String>(
  context,
  builder: (_) => _EscalateSheet(wo: wo, reasons: reasons, packId: packId),
);

class _EscalateSheet extends StatefulWidget {
  const _EscalateSheet({required this.wo, required this.reasons, this.packId});
  final WorkOrder wo;
  final List<WoEscalateReason> reasons;
  final String? packId;

  @override
  State<_EscalateSheet> createState() => _EscalateSheetState();
}

class _EscalateSheetState extends State<_EscalateSheet> {
  int _reason = 0;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = widget.wo;
    final a = wo.asset;
    final ctx = <(String, String)>[
      ('Station', a.stationName),
      ('Cabinet', a.cabinetId ?? '—'),
      ('Bay', a.bayNumber == null ? '—' : 'Bay ${a.bayNumber}'),
      ('Pack', widget.packId ?? a.packId ?? '—'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const BmsIconTile(icon: BmsIcons.arrowUp, size: 44, radius: 14, iconSize: 20, tone: BmsTone.warn),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Escalate ${wo.id}', style: SvcText.strong(18, t.text)),
                  Text('Goes to Super Admin · you stay in the loop', style: SvcText.s(12, color: t.mute)),
                ],
              ),
            ),
            BmsIconButton(icon: BmsIcons.close, semanticLabel: 'Close', onPressed: () => Navigator.pop(context)),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  BmsIcon(BmsIcons.lock, size: 12, color: t.mute, strokeWidth: 2.4),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'FILLED IN FROM ${wo.id} · NOTHING TO PICK',
                      style: SvcText.s(11, color: t.mute, weight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final (i, c) in ctx.indexed) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                        decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(11)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.$1, style: SvcText.s(10, color: t.mute)),
                            Text(c.$2, style: SvcText.strong(12, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Why are you escalating?', style: SvcText.strong(14, t.text)),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var col = 0; col < 2; col++) ...[
              if (col > 0) const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: [
                    for (var r = col; r < widget.reasons.length; r += 2) ...[
                      if (r >= 2) const SizedBox(height: 8),
                      _tile(t, r, t.tone(widget.reasons[r].tone).$2),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
          child: TextField(
            key: const Key('reason-field'),
            controller: _note,
            style: SvcText.s(14, color: t.text),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Add a note for Super Admin (optional)',
              hintStyle: SvcText.s(14, color: t.mute),
            ),
          ),
        ),
        const SizedBox(height: 14),
        BmsButton(
          label: 'Send to Super Admin',
          trailingIcon: SvcIcons.arrowRight,
          height: 54,
          radius: 18,
          onPressed: () {
            final n = _note.text.trim();
            Navigator.pop(context, n.isEmpty ? widget.reasons[_reason].label : '${widget.reasons[_reason].label}: $n');
          },
        ),
      ],
    );
  }

  Widget _tile(BmsTokens t, int i, Color c) {
    final r = widget.reasons[i];
    final on = i == _reason;
    return Semantics(
      button: true,
      selected: on,
      label: r.label,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: () => setState(() => _reason = i),
        borderRadius: BorderRadius.circular(16),
        decoration: BoxDecoration(
          color: on ? t.surf : t.bg,
          border: Border.all(color: on ? t.accText : t.line, width: 1.5),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(10)),
                child: Center(child: BmsIcon(r.icon, size: 16, color: c, strokeWidth: 2.2)),
              ),
              const SizedBox(height: 6),
              Text(r.label, style: SvcText.strong(13, t.text)),
              const SizedBox(height: 6),
              Text(r.sub, style: SvcText.s(11, color: t.mute, height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}
