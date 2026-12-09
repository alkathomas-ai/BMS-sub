import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_sheet.dart';

const _reasons = [
  ('Still overheating', BmsIcons.temp),
  ('Door won’t close', BmsIcons.lock),
  ('Something else', BmsIcons.dots),
];

/// "Bay 4 still has a problem?" — completes with the chosen reason.
Future<String?> showNotFixedSheet(
  BuildContext context, {
  required String asset,
  required String woId,
  required String to,
}) => showSmSheet<String>(
  context,
  builder: (_) => _NotFixedBody(asset: asset, woId: woId, to: to),
);

class _NotFixedBody extends StatefulWidget {
  const _NotFixedBody({required this.asset, required this.woId, required this.to});
  final String asset;
  final String woId;
  final String to;

  @override
  State<_NotFixedBody> createState() => _NotFixedBodyState();
}

class _NotFixedBodyState extends State<_NotFixedBody> {
  String _reason = _reasons.first.$1;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        SmSheetTitle(
          title: '${widget.asset} still has a problem?',
          subtitle: '${widget.to} reopens ${widget.woId} and the bay stays locked.',
          leading: const SmIconTile(icon: BmsIcons.cycle, tone: BmsTone.bad, size: 44, radius: 14, iconSize: 22),
        ),
        Column(
          spacing: 8,
          children: [
            for (final (label, icon) in _reasons)
              Semantics(
                selected: label == _reason,
                inMutuallyExclusiveGroup: true,
                button: true,
                label: label,
                excludeSemantics: true,
                child: BmsTap(
                  onTap: () => setState(() => _reason = label),
                  radius: 14,
                  color: label == _reason ? t.badBg : t.bg,
                  border: Border.all(color: label == _reason ? t.bad : t.line, width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: 50,
                    child: Row(
                      spacing: 10,
                      children: [
                        BmsIcon(icon, size: 17, color: label == _reason ? t.bad : t.text, strokeWidth: 1.9),
                        Text(
                          label,
                          style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        BmsButton(
          label: 'Send to ${widget.to}',
          variant: BmsButtonVariant.danger,
          height: 54,
          radius: 16,
          onPressed: () => Navigator.of(context).pop(_reason),
        ),
      ],
    );
  }
}
