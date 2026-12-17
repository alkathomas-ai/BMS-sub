import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_type.dart';
import '../../domain/case_view.dart';

/// Status card: 5-step progress (with labels) on top, then tone tile,
/// headline and subline. Light card, no dark hero (brief §1).
class CaseHero extends StatelessWidget {
  const CaseHero({super.key, required this.view});
  final CaseView view;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (icon, headline, sub, pulse) = view.hero;
    final (_, tone) = view.chip;
    final (_, fg) = t.tone(tone);
    return SmCard(
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          SmWoProgressBar(progress: view.progress, labels: true),
          Row(
            spacing: 12,
            children: [
              Pulse(
                enabled: pulse,
                color: fg,
                radius: 16,
                child: SmIconTile(icon: icon, tone: tone, size: 48, radius: 16, iconSize: 24),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(headline, style: SmType.header.copyWith(color: t.text)),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Station1 · C1 · Bay 4" row → Bay control.
class AssetRow extends StatelessWidget {
  const AssetRow({super.key, required this.view, required this.onTap});
  final CaseView view;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (sub, ok) = view.assetRow;
    final charger = view.asset.kind == AssetKind.charger;
    return SmCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      semanticLabel: '${view.asset.label}. $sub',
      child: Row(
        spacing: 12,
        children: [
          SmIconTile(
            icon: charger ? BmsIcons.plug : BmsIcons.cabinet,
            tone: ok ? BmsTone.ok : BmsTone.bad,
            size: 44,
            radius: 14,
            iconSize: 22,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  view.asset.label,
                  style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
                Text(
                  sub,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if (onTap != null) BmsIcon(BmsIcons.chevron, size: 18, color: t.mute, strokeWidth: 2.2),
        ],
      ),
    );
  }
}

/// Question / reopened banners. (No door banner: the engineer opens the
/// bay door from the Service app; brief §4.)
class CaseBannerView extends StatelessWidget {
  const CaseBannerView({super.key, required this.banner, required this.onReply});
  final CaseBanner banner;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget person(String initials, bool accent, Color? bg, String title, String quote) => Row(
      spacing: 12,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg ?? (accent ? t.acc : t.surf), shape: BoxShape.circle),
          child: Text(
            initials,
            style: BmsType.caption.copyWith(color: accent ? t.onAcc : t.text, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
              ),
              Text(
                quote,
                style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
    String at(DateTime? d) => d == null ? '' : ' · ${BmsFormat.hm(d)}';
    final content = switch (banner) {
      QuestionBanner(:final from, :final text, at: final time) => _box(t.warnBg, [
        person(SmFormat.initials(SmRoles.firstName(from)), false, t.surf, '$from asks${at(time)}', '“$text”'),
        SmPrimaryButton.compact(
          label: 'Reply to ${SmRoles.firstName(from)}',
          icon: BmsIcons.msg,
          height: 44,
          onPressed: onReply,
        ),
      ]),
      ReopenedBanner(:final reason, :final to) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(20)),
        child: Row(
          spacing: 12,
          children: [
            SmIconTile(icon: BmsIcons.cycle, size: 44, radius: 14, iconSize: 22, background: t.surf, foreground: t.bad),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    'Reported as not fixed',
                    style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '“$reason” · sent back to $to · bay stays locked',
                    style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    };
    return Semantics(liveRegion: true, child: content);
  }

  Widget _box(Color bg, List<Widget> children) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: children),
  );
}

/// Engineer card with Call / Message.
class EngineerCardView extends StatelessWidget {
  const EngineerCardView({super.key, required this.card, required this.onCall, required this.onMessage});
  final EngineerCard card;
  final VoidCallback? onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget action(String label, String icon, VoidCallback? onTap) => Expanded(
      child: SmSecondaryButton(
        label: label,
        icon: icon,
        iconSize: 15,
        height: 42,
        radius: 12,
        background: t.surf2,
        bordered: false,
        onPressed: onTap,
      ),
    );
    return SmCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              SmAvatar(SmFormat.initials(card.name), accent: true, fontSize: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      SmRoles.withRole(card.name, SmRoles.engineer),
                      style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    if (card.sub.isNotEmpty)
                      Text(
                        card.sub,
                        style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                      ),
                  ],
                ),
              ),
              SmTag(
                label: card.tag,
                tone: card.tone,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                radius: 8,
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              action('Call', BmsIcons.phone, onCall),
              action('Message', BmsIcons.msg, onMessage),
            ],
          ),
        ],
      ),
    );
  }
}
