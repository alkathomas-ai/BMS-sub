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
                  SizedBox(
                    width: 92,
                    child: SvcCabinetThumb(radius: 14, label: 'Photo from ${SvcFormat.first(i.reportedByName)}'),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${SvcFormat.first(i.reportedByName).toUpperCase()}’S NOTE',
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
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.62),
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
