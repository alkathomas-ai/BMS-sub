import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

class SmTimelineItem {
  const SmTimelineItem({required this.title, required this.icon, required this.tone, this.subtitle});
  final String title;
  final String? subtitle;
  final String icon;
  final BmsTone tone;
}

/// Artifact timeline: tone-tinted icon circles on a 2px rail, bold title and
/// muted subline. The last row has no rail.
class SmTimeline extends StatelessWidget {
  const SmTimeline({super.key, required this.items, this.circle = 32, this.titleSize = 14});
  final List<SmTimelineItem> items;
  final double circle;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: circle,
                  child: Column(
                    children: [
                      Container(
                        width: circle,
                        height: circle,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: t.tone(items[i].tone).$1, shape: BoxShape.circle),
                        child: BmsIcon(
                          items[i].icon,
                          size: circle < 32 ? 14 : 15,
                          color: t.tone(items[i].tone).$2,
                          strokeWidth: circle < 32 ? 2.2 : 2,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          constraints: const BoxConstraints(minHeight: 8),
                          color: i == items.length - 1 ? Colors.transparent : t.line,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 5, 0, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          items[i].title,
                          style: BmsType.meta.copyWith(color: t.text, fontSize: titleSize, fontWeight: FontWeight.w700),
                        ),
                        if (items[i].subtitle != null)
                          Text(
                            items[i].subtitle!,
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
