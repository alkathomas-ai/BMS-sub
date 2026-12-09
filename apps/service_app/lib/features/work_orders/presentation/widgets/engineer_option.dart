import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';

/// Sub-line for an engineer: current job, base depot or off-shift note.
String engineerSub(Engineer e, List<WorkOrder> jobs) {
  if (e.availability == EngineerAvailability.offline) return 'Off shift · ${e.base ?? 'depot'}';
  final job = jobs.where((w) => w.assigneeId == e.id && w.status.isActiveForEngineer).firstOrNull;
  if (job != null) return 'On ${job.id} · ${job.title}';
  if (e.availability == EngineerAvailability.busy) {
    return 'On ${e.activeJobs} ${e.activeJobs == 1 ? 'job' : 'jobs'} · ${e.base ?? 'depot'}';
  }
  final km = e.distanceKm ?? 0;
  return '${e.base ?? 'Depot'} · ETA ${(km * 5).clamp(3, 45).round()} min';
}

/// Radio card for picking an engineer (Assign / WO detail / Reassign).
class EngineerOption extends StatelessWidget {
  const EngineerOption({
    super.key,
    required this.engineer,
    required this.selected,
    required this.onTap,
    this.bestFit = false,
    this.sub,
    this.tag,
    this.compact = false,
  });

  final Engineer engineer;
  final bool selected;
  final VoidCallback onTap;
  final bool bestFit;
  final String? sub;

  /// Overrides the status tag ("Current" in the reassign sheet).
  final String? tag;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final off = e.availability == EngineerAvailability.offline;
    final (ring, chipBg, chipFg) = availabilityColors(t, e.availability);
    return SvcRadioCard(
      selected: selected,
      enabled: !off,
      tintSelected: !compact,
      background: compact ? t.bg : null,
      radius: compact ? 16 : 18,
      onTap: onTap,
      semanticLabel: '${e.name}, ${tag ?? e.availability.label}',
      child: Row(
        children: [
          SvcAvatar(
            initials: SvcFormat.initials(e.name),
            size: compact ? 36 : 46,
            ring: compact ? null : (selected ? t.acc : ring),
            highlighted: selected,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        e.name,
                        style: SvcText.strong(compact ? 14 : 15, t.text),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (bestFit) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BmsIcon(BmsIcons.star, size: 10, color: t.accText),
                            const SizedBox(width: 3),
                            Text(
                              'BEST FIT',
                              style: SvcText.s(10, color: t.accText, weight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub!,
                    style: SvcText.s(12, color: t.mute),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(8)),
                child: Text(tag ?? e.availability.label, style: SvcText.strong(11, chipFg)),
              ),
              if (e.distanceKm != null) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BmsIcon(BmsIcons.nav, size: 12, color: t.mute),
                    const SizedBox(width: 3),
                    Text(
                      BmsFormat.km(e.distanceKm!),
                      style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ],
          ),
          if (!compact) ...[const SizedBox(width: 10), SvcRadio(selected: selected)],
        ],
      ),
    );
  }
}
