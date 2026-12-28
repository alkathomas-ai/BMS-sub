import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';

/// Reporter card: 44 lime avatar, "Sneha Pillai · Station Manager", station + priority.
class ReporterCard extends StatelessWidget {
  const ReporterCard({super.key, required this.issue});
  final Issue issue;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      child: Row(
        children: [
          SvcAvatar(initials: SvcFormat.initials(issue.reportedByName), size: 44, highlighted: true, fontSize: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${issue.reportedByName} · Station Manager', style: SvcText.strong(15, t.text)),
                Text(
                  '${issue.asset.stationName} · asked for ${issue.priority.label} priority',
                  style: SvcText.s(12, color: t.mute),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Asset card: bay row, 3 reading tiles, photo + reporter note.
class AssetCard extends StatelessWidget {
  const AssetCard({super.key, required this.issue});
  final Issue issue;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final i = issue;
    Widget reading(String value, String label, {bool bad = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: bad ? t.badBg : t.surf2, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: SvcText.strong(16, bad ? t.bad : t.text)),
            Text(label, style: SvcText.s(11, color: t.mute)),
          ],
        ),
      ),
    );
    return BmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const BmsIconTile(icon: BmsIcons.cabinet, size: 44, radius: 14, iconSize: 22, tone: BmsTone.bad),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.asset.label, style: SvcText.strong(15, t.text)),
                    Text(
                      [
                        if (i.asset.packId != null) i.asset.packId!,
                        'locked for riders since ${BmsFormat.hm(i.createdAt)}',
                      ].join(' · '),
                      style: SvcText.s(12, color: t.mute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              reading(i.maxCellTempC == null ? '—' : '${i.maxCellTempC!.round()} °C', 'max cell', bad: true),
              const SizedBox(width: 8),
              reading(i.faultCode ?? '—', 'fault code'),
              const SizedBox(width: 8),
              reading(i.soc == null ? '—' : '${i.soc}%', 'charge'),
            ],
          ),
          if (i.note.isNotEmpty || i.photos.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (i.photos.isNotEmpty) ...[
                  _BayPhotoTile(
                    semanticLabel: 'Open ${SvcFormat.first(i.reportedByName)}’s photo of ${i.asset.label}',
                    title: 'Bay photo',
                    meta: '${BmsFormat.hm(i.createdAt)} · 1 of ${i.photos.length}',
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${SvcFormat.first(i.reportedByName).toUpperCase()}’S NOTE · ${BmsFormat.hm(i.createdAt)}',
                        style: SvcText.s(11, color: t.mute, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(i.note.isEmpty ? '—' : '“${i.note}”', style: SvcText.s(14, color: t.text, height: 1.45)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Chat bubble: mine right-aligned lime, theirs left `t.surf2`.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, required this.mine});
  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final m = message;
    final name = m.senderName ?? '';
    final meta = [
      if (mine) 'You' else name,
      BmsFormat.hm(m.sentAt),
      if (mine && m.receipt == MessageReceipt.read) 'read',
      if (m.photo != null) '1 photo',
    ].join(' · ');
    final avatar = SvcAvatar(
      initials: mine ? 'VK' : SvcFormat.initials(name.isEmpty ? '?' : name),
      size: 28,
      highlighted: !mine,
      fontSize: 10,
    );
    final bubble = Flexible(
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: mine ? t.acc : t.surf2, borderRadius: BorderRadius.circular(14)),
              child: Text(m.text, style: SvcText.s(14, color: mine ? t.onAcc : t.text, height: 1.4)),
            ),
          ),
          const SizedBox(height: 3),
          Text(meta, style: SvcText.s(11, color: t.mute)),
        ],
      ),
    );
    return Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: mine ? [bubble, const SizedBox(width: 8), avatar] : [avatar, const SizedBox(width: 8), bubble],
    );
  }
}

/// 92x92 photo button (v2): camera glyph, expand corner, caption.
class _BayPhotoTile extends StatelessWidget {
  const _BayPhotoTile({required this.semanticLabel, required this.title, required this.meta});
  final String semanticLabel;
  final String title;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        width: 92,
        height: 92 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: BmsIcon(BmsIcons.camera, size: 20, color: t.mute),
            ),
            Align(
              alignment: Alignment.topRight,
              child: BmsIcon('M15 3h6v6M9 21H3v-6M21 3l-7 7M3 21l7-7', size: 12, color: t.mute, strokeWidth: 2.4),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: SvcText.strong(12, t.text)),
                  Text(
                    meta,
                    style: SvcText.s(11, color: t.mute),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
