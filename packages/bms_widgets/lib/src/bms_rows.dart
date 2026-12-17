import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_chip.dart';
import 'bms_icon.dart';
import 'bms_icons.dart';
import 'bms_pressable.dart';

/// Small KPI tile: icon tile, big value, caption (artifacts' 4-up KPI grid).
class BmsKpiTile extends StatelessWidget {
  const BmsKpiTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.tone = BmsTone.ok,
    this.onTap,
  });
  final String value;
  final String label;
  final String icon;
  final BmsTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$value $label',
      button: onTap != null,
      excludeSemantics: true,
      child: Material(
        color: t.surf,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: t.line),
        ),
        child: BmsPressable(
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BmsIconTile(icon: icon, tone: tone, size: 28, iconSize: 15, radius: 9, strokeWidth: 2.2),
                  const SizedBox(height: 6),
                  Text(value, style: BmsType.headline.copyWith(fontSize: 20, height: 1, color: t.text)),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: BmsType.overline.copyWith(letterSpacing: 0, fontWeight: FontWeight.w500, color: t.mute),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Label / value row used in detail cards.
class BmsKeyValue extends StatelessWidget {
  const BmsKeyValue({super.key, required this.label, required this.value, this.valueColor, this.icon});
  final String label;
  final String value;
  final Color? valueColor;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          if (icon != null) ...[BmsIcon(icon!, size: 16, color: t.mute), const SizedBox(width: 8)],
          Expanded(
            child: Text(
              label,
              style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: BmsType.meta.copyWith(color: valueColor ?? t.text, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Navigable list row: leading icon tile, title, subtitle, trailing.
class BmsListRow extends StatelessWidget {
  const BmsListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.tone = BmsTone.mute,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final String? icon;
  final BmsTone tone;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsPressable(
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 12),
              ] else if (icon != null) ...[
                BmsIconTile(icon: icon!, tone: tone, size: 40),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              if (onTap != null && showChevron) ...[
                const SizedBox(width: 6),
                BmsIcon(BmsIcons.chevron, size: 18, color: t.mute),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Timeline entry (work order history, swap steps).
class BmsTimelineEntry {
  const BmsTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.tone = BmsTone.ok,
    this.done = true,
    this.current = false,
  });
  final String title;
  final String? subtitle;
  final String? time;
  final BmsTone tone;
  final bool done;
  final bool current;
}

class BmsTimeline extends StatelessWidget {
  const BmsTimeline({super.key, required this.entries});
  final List<BmsTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: entries[i].done ? t.tone(entries[i].tone).$2 : t.bg,
                          border: Border.all(
                            color: entries[i].done || entries[i].current ? t.tone(entries[i].tone).$2 : t.line2,
                            width: 2,
                          ),
                        ),
                      ),
                      if (i < entries.length - 1)
                        Expanded(
                          child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 2), color: t.line),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < entries.length - 1 ? 14 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entries[i].title,
                                style: BmsType.meta.copyWith(
                                  color: entries[i].done || entries[i].current ? t.text : t.mute,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (entries[i].time != null)
                              Text(
                                entries[i].time!,
                                style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                              ),
                          ],
                        ),
                        if (entries[i].subtitle != null)
                          Text(
                            entries[i].subtitle!,
                            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Toggle row (settings).
class BmsSwitchRow extends StatelessWidget {
  const BmsSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: BmsListRow(
      title: title,
      subtitle: subtitle,
      icon: icon,
      showChevron: false,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    ),
  );
}

/// Checklist row (inspection / safety checks).
class BmsCheckRow extends StatelessWidget {
  const BmsCheckRow({super.key, required this.label, required this.checked, this.onChanged, this.subtitle});
  final String label;
  final String? subtitle;
  final bool checked;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return MergeSemantics(
      child: BmsPressable(
        enabled: onChanged != null,
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(!checked),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: BmsMotion.fast,
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: checked ? t.acc : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: checked ? t.acc : t.line2, width: 1.5),
                  ),
                  child: checked
                      ? Center(child: BmsIcon(BmsIcons.check, size: 16, color: t.onAcc, strokeWidth: 2.6))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: BmsType.body.copyWith(color: t.text)),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
                Semantics(checked: checked, child: const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
