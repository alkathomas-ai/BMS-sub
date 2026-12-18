import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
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

/// ETA + distance for the right-hand line ("6 min · 1.2 km").
String engineerDist(Engineer e) {
  final km = e.distanceKm;
  if (km == null) return '';
  if (e.availability == EngineerAvailability.offline) return BmsFormat.km(km);
  return '${(km * 5).clamp(3, 45).round()} min · ${BmsFormat.km(km)}';
}

/// v2 radio row for picking an engineer (Assign / WO detail / Reassign):
/// 36px avatar, name + sub, coloured status dot + tag, "ETA · km".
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

  /// Inside a sheet: `t.bg` background instead of `t.surf`.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final off = e.availability == EngineerAvailability.offline;
    final tagColor = tag != null
        ? t.accText
        : switch (e.availability) {
            EngineerAvailability.available => t.accText,
            EngineerAvailability.busy => t.warn,
            EngineerAvailability.offline => t.mute,
          };
    final dist = engineerDist(e);
    return SvcRadioCard(
      selected: selected,
      enabled: !off,
      background: compact ? t.bg : t.surf,
      radius: 16,
      onTap: onTap,
      semanticLabel: '${e.name}, ${tag ?? e.availability.label}',
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
            child: Text(
              SvcFormat.initials(e.name),
              style: SvcText.s(12, color: t.text, weight: FontWeight.w700, height: 1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(e.name, style: SvcText.strong(14, t.text), overflow: TextOverflow.ellipsis),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvcDot(color: tagColor, size: 6),
                  const SizedBox(width: 5),
                  Text(
                    tag ?? e.availability.label,
                    style: SvcText.s(12, color: tagColor, weight: FontWeight.w700),
                  ),
                ],
              ),
              if (dist.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(dist, style: SvcText.s(12, color: t.mute)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
