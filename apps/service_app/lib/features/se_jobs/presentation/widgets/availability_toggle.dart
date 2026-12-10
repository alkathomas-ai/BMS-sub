import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';

/// Available / Off shift radio segmented on the hero (`t.hTint` track).
/// "On job" (busy) is automatic, so it shows as Available.
class AvailabilityToggle extends StatelessWidget {
  const AvailabilityToggle({super.key, required this.value, required this.onChanged});
  final EngineerAvailability value;
  final ValueChanged<EngineerAvailability> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final selected = value == EngineerAvailability.offline
        ? EngineerAvailability.offline
        : EngineerAvailability.available;
    Widget seg(EngineerAvailability a, String label, Color dot) {
      final on = a == selected;
      return Expanded(
        child: Semantics(
          selected: on,
          inMutuallyExclusiveGroup: true,
          button: true,
          label: label,
          excludeSemantics: true,
          child: BmsPressable(
            key: ValueKey(a),
            onTap: on ? null : () => onChanged(a),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: on ? (t.isDark ? t.hText : const Color(0xFFFFFFFF)) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: on && !t.isDark ? t.hSelShadow : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvcDot(color: dot),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: SvcText.strong(14, on ? (t.isDark ? t.hero : t.hText) : t.hMute),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.hTint, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          seg(EngineerAvailability.available, 'Available', t.hRing),
          const SizedBox(width: 4),
          seg(EngineerAvailability.offline, 'Off shift', t.hMute),
        ],
      ),
    );
  }
}
