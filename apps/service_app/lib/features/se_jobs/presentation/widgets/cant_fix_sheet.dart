import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';
import '../cubit/repair_cubit.dart';

/// "Can’t fix it?" sheet. Returns (reason title, finding).
Future<(String, String)?> showCantFixSheet(BuildContext context, {required String bayLabel}) =>
    showSvcSheet<(String, String)>(context, builder: (_) => _CantFixSheet(bayLabel: bayLabel));

class _CantFixSheet extends StatefulWidget {
  const _CantFixSheet({required this.bayLabel});
  final String bayLabel;

  @override
  State<_CantFixSheet> createState() => _CantFixSheetState();
}

class _CantFixSheetState extends State<_CantFixSheet> {
  final _finding = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _finding.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const icons = [BmsIcons.box, BmsIcons.users, BmsIcons.alert, BmsIcons.dots];
    const tones = [BmsTone.info, BmsTone.ok, BmsTone.bad, BmsTone.mute];
    Widget option(int i) {
      final (title, sub) = holdReasons[i];
      final on = _reason == title;
      return SvcRadioCard(
        selected: on,
        tintSelected: true,
        background: t.bg,
        radius: 16,
        padding: const EdgeInsets.all(10),
        semanticLabel: title,
        onTap: () => setState(() => _reason = title),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BmsIconTile(icon: icons[i], tone: tones[i], size: 30, radius: 10, iconSize: 16),
              const SizedBox(height: 8),
              Text(title, style: SvcText.strong(13, t.text)),
              Text(sub, style: SvcText.s(11, color: t.mute)),
            ],
          ),
        ),
      );
    }

    final ready = _reason != null && _finding.text.trim().isNotEmpty;
    return SvcSheetBody(
      title: 'Can’t fix it?',
      subtitle:
          'The job goes on hold and the Service Manager decides the next step. ${widget.bayLabel} stays locked for riders.',
      children: [
        SvcGrid(gap: 8, children: [for (var i = 0; i < holdReasons.length; i++) option(i)]),
        SvcTextArea(
          fieldKey: const Key('finding-field'),
          label: 'What did you find? (required)',
          controller: _finding,
          hint: 'e.g. Fan seized, no spare 92 mm fan in van',
          rows: 2,
          inSheet: true,
          onChanged: (_) => setState(() {}),
        ),
        if (_reason == null)
          const SvcDisabledButton(label: 'Pick a reason')
        else
          BmsButton(
            label: 'Put on hold · tell Service Manager',
            height: 54,
            radius: 16,
            onPressed: ready ? () => Navigator.pop(context, (_reason!, _finding.text.trim())) : null,
          ),
      ],
    );
  }
}
