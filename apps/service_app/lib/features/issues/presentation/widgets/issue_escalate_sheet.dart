import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';

const String issueArrowUpIcon = BmsIcons.arrowUp;

/// v2 "Escalate this issue" sheet: context strip + reason grid + optional
/// note, then a "Sent to Super Admin" confirmation. Display-only: there is no
/// issue-escalation endpoint, so confirming just shows the sent state.
Future<void> showIssueEscalateSheet(BuildContext context, Issue issue, {required VoidCallback onWorkOrders}) =>
    showSvcSheet<void>(
      context,
      builder: (_) => _EscalateSheet(issue: issue, onWorkOrders: onWorkOrders),
    );

class _Reason {
  const _Reason(this.label, this.sub, this.icon);
  final String label;
  final String sub;
  final String icon;
}

const _reasons = [
  _Reason(
    'Safety risk',
    'Fire, smoke or damage',
    'M12 9v4M12 17h.01M10.3 3.9L2 18a2 2 0 0 0 1.7 3h16.6a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z',
  ),
  _Reason('Repeat fault', 'Same bay failed before', BmsIcons.cycle),
  _Reason('Needs vendor', 'OEM or warranty call', BmsIcons.box),
  _Reason('No engineer free', 'Whole team is busy', BmsIcons.user),
];

class _EscalateSheet extends StatefulWidget {
  const _EscalateSheet({required this.issue, required this.onWorkOrders});
  final Issue issue;
  final VoidCallback onWorkOrders;

  @override
  State<_EscalateSheet> createState() => _EscalateSheetState();
}

class _EscalateSheetState extends State<_EscalateSheet> {
  int _reason = 1;
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return _sent ? _done(t) : _form(t);
  }

  Widget _form(BmsTokens t) {
    final a = widget.issue.asset;
    final ctx = <(String, String)>[
      ('Station', a.stationName),
      ('Cabinet', a.cabinetId ?? '—'),
      ('Bay', a.bayNumber == null ? '—' : 'Bay ${a.bayNumber}'),
      ('Pack', a.packId ?? '—'),
    ];
    final reasonColors = [t.bad, t.warn, t.info, t.mute];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const BmsIconTile(icon: issueArrowUpIcon, size: 44, radius: 14, iconSize: 20, tone: BmsTone.warn),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Escalate this issue', style: SvcText.strong(18, t.text)),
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
                  Text(
                    'FILLED IN FROM THE REPORT · NOTHING TO PICK',
                    style: SvcText.s(11, color: t.mute, weight: FontWeight.w800),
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
                            Text(
                              c.$2,
                              style: SvcText.strong(12, t.text),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
        ),
        const SizedBox(height: 14),
        Text('Why are you escalating?', style: SvcText.strong(14, t.text)),
        const SizedBox(height: 14),
        Row(
          children: [
            for (var c = 0; c < 2; c++) ...[
              if (c > 0) const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: [
                    for (var r = c; r < _reasons.length; r += 2) ...[
                      if (r >= 2) const SizedBox(height: 8),
                      _reasonTile(t, r, reasonColors[r]),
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
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
          child: Text('Add a note for Super Admin (optional)', style: SvcText.s(14, color: t.mute)),
        ),
        const SizedBox(height: 14),
        BmsButton(
          label: 'Send to Super Admin',
          trailingIcon: SvcIcons.arrowRight,
          height: 54,
          radius: 18,
          onPressed: () => setState(() => _sent = true),
        ),
      ],
    );
  }

  Widget _reasonTile(BmsTokens t, int i, Color c) {
    final r = _reasons[i];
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
          color: on ? t.warnBg : t.bg,
          border: Border.all(color: on ? t.warn : t.line, width: 1.5),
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

  Widget _done(BmsTokens t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: t.warnBg, shape: BoxShape.circle),
            child: Center(child: BmsIcon(BmsIcons.check, size: 30, color: t.warn, strokeWidth: 2.6)),
          ),
        ),
        const SizedBox(height: 10),
        Text('Sent to Super Admin', textAlign: TextAlign.center, style: SvcText.strong(19, t.text)),
        const SizedBox(height: 10),
        Text(
          'Reason: ${_reasons[_reason].label.toLowerCase()}. Super Admin decides the next step. '
          'The issue shows under Escalated on your Work orders board.',
          textAlign: TextAlign.center,
          style: SvcText.s(13, color: t.mute, height: 1.4),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: BmsButton.secondary(
                label: 'Done',
                height: 50,
                radius: 16,
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BmsButton(
                label: 'Work orders',
                height: 50,
                radius: 16,
                onPressed: () {
                  Navigator.pop(context);
                  widget.onWorkOrders();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
