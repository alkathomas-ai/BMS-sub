import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_pressable.dart';

/// Segmented control: `t.surf2` track, selected segment uses `t.hSel`
/// with `t.hSelShadow` (artifact pattern for tabs like "Today · Week").
class BmsSegmented<T> extends StatelessWidget {
  const BmsSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 44,
  });

  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final (v, label) in segments)
            Expanded(
              child: Semantics(
                selected: v == value,
                button: true,
                child: BmsPressable(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: BmsMotion.fast,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == value ? t.hSel : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: v == value ? t.hSelShadow : null,
                    ),
                    child: Text(
                      label,
                      style: BmsType.meta.copyWith(
                        color: v == value ? t.hSelText : t.mute,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
