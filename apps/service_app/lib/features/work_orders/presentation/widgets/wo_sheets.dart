import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';
import 'engineer_option.dart';

/// "Change priority" sheet. Returns the picked priority.
Future<Priority?> showPrioritySheet(BuildContext context, Priority current) => showSvcSheet<Priority>(
  context,
  builder: (ctx) {
    final t = ctx.bms;
    return SvcSheetBody(
      title: 'Change priority',
      subtitle: 'The due time is recalculated from when the work order was raised.',
      children: [
        for (final p in Priority.values)
          SvcRadioCard(
            selected: p == current,
            background: t.bg,
            radius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onTap: () => Navigator.pop(ctx, p),
            semanticLabel: p.label,
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  SvcSwatch(color: priorityColor(t, p), size: 10),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.label,
                      style: SvcText.s(15, color: t.text, weight: FontWeight.w600),
                    ),
                  ),
                  Text('Due in ${p.sla.inHours} h', style: SvcText.s(13, color: t.mute)),
                ],
              ),
            ),
          ),
      ],
    );
  },
);

/// Reason sheet (escalate / return / decline): required textarea + confirm.
/// Returns the trimmed reason, or null when dismissed.
Future<String?> showReasonSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required String hint,
  required String confirmLabel,
  String label = 'Reason (required)',
  int rows = 4,
  String initial = '',
  ReasonButtonStyle style = ReasonButtonStyle.danger,
}) => showSvcSheet<String>(
  context,
  builder: (_) => _ReasonSheet(
    title: title,
    subtitle: subtitle,
    hint: hint,
    confirmLabel: confirmLabel,
    label: label,
    rows: rows,
    initial: initial,
    style: style,
  ),
);

enum ReasonButtonStyle { danger, primary, secondary, inverse }

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({
    required this.title,
    required this.subtitle,
    required this.hint,
    required this.confirmLabel,
    required this.label,
    required this.rows,
    required this.initial,
    required this.style,
  });

  final String title;
  final String? subtitle;
  final String hint;
  final String confirmLabel;
  final String label;
  final int rows;
  final String initial;
  final ReasonButtonStyle style;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ok = _c.text.trim().isNotEmpty;
    void submit() => Navigator.pop(context, _c.text.trim());
    final onPressed = ok ? submit : null;
    return SvcSheetBody(
      title: widget.title,
      subtitle: widget.subtitle,
      children: [
        SvcTextArea(
          fieldKey: const Key('reason-field'),
          label: widget.label,
          controller: _c,
          hint: widget.hint,
          rows: widget.rows,
          inSheet: true,
          onChanged: (_) => setState(() {}),
        ),
        switch (widget.style) {
          ReasonButtonStyle.danger => SvcDangerButton(label: widget.confirmLabel, onPressed: onPressed),
          ReasonButtonStyle.primary => BmsButton(
            label: widget.confirmLabel,
            height: 54,
            radius: 16,
            onPressed: onPressed,
          ),
          ReasonButtonStyle.secondary => BmsButton.secondary(
            label: widget.confirmLabel,
            height: 54,
            radius: 16,
            onPressed: onPressed,
          ),
          ReasonButtonStyle.inverse => BmsButton(
            label: widget.confirmLabel,
            height: 54,
            radius: 16,
            variant: BmsButtonVariant.inverse,
            onPressed: onPressed,
          ),
        },
      ],
    );
  }
}

/// "Reassign engineer" sheet. Returns the picked engineer id.
Future<String?> showReassignSheet(
  BuildContext context, {
  required WorkOrder workOrder,
  required List<Engineer> engineers,
}) => showSvcSheet<String>(
  context,
  builder: (_) => _ReassignSheet(workOrder: workOrder, engineers: engineers),
);

class _ReassignSheet extends StatefulWidget {
  const _ReassignSheet({required this.workOrder, required this.engineers});
  final WorkOrder workOrder;
  final List<Engineer> engineers;

  @override
  State<_ReassignSheet> createState() => _ReassignSheetState();
}

class _ReassignSheetState extends State<_ReassignSheet> {
  late String? _pick = widget.workOrder.assigneeId;

  @override
  Widget build(BuildContext context) {
    final current = widget.workOrder.assigneeId;
    final first = SvcFormat.first(widget.workOrder.assigneeName);
    final picked = widget.engineers.where((e) => e.id == _pick).firstOrNull;
    return SvcSheetBody(
      title: 'Reassign engineer',
      subtitle: '$first is told the job has moved. The new engineer gets it in My jobs.',
      gap: 8,
      children: [
        for (final e in widget.engineers)
          EngineerOption(
            engineer: e,
            compact: true,
            selected: e.id == _pick,
            tag: e.id == current ? 'Current' : null,
            onTap: () => setState(() => _pick = e.id),
          ),
        const SizedBox(height: 4),
        if (_pick == current || picked == null)
          const SvcDisabledButton(label: 'Pick a different engineer')
        else
          BmsButton(
            label: 'Reassign to ${SvcFormat.first(picked.name)}',
            height: 54,
            radius: 16,
            onPressed: () => Navigator.pop(context, _pick),
          ),
      ],
    );
  }
}
