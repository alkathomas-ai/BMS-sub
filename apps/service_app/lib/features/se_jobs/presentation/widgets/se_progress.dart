import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';
import '../cubit/job_detail_cubit.dart';

/// 5-step progress: Accept → Travel → Arrive → Repair → Resolve.
class SeProgress extends StatelessWidget {
  const SeProgress({super.key, required this.step, this.labels = seSteps, this.centered = false});

  /// Current step index (0–4); 5 = all done.
  final int step;

  /// Step captions (Home uses Accept / Travel / Open bay / Repair / Resolve).
  final List<String> labels;

  /// Centre the captions under their bars (Home card).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: step >= labels.length ? 'All steps done' : 'Step ${step + 1} of 5, ${labels[step]}',
      child: Row(
        children: [
          for (final (i, label) in labels.indexed) ...[
            if (i > 0) SizedBox(width: centered ? 4 : 6),
            Expanded(
              child: Column(
                crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < step ? t.acc : (i == step ? t.accText : t.surf2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: SvcText.s(
                      11,
                      color: i <= step ? t.text : t.mute,
                      weight: i == step ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
