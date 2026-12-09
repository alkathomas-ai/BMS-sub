import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../domain/case_view.dart';

/// Status hero: tone tile, headline, subline, 9-segment progress.
class CaseHero extends StatelessWidget {
  const CaseHero({super.key, required this.view});
  final CaseView view;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (icon, headline, sub, pulse) = view.hero;
    final (_, tone) = view.chip;
    final (_, fg) = t.tone(tone);
    final mi = view.progressIndex;
    return SmHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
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
                      Text(headline, style: BmsType.headline.copyWith(color: t.hText, letterSpacing: 0)),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          style: BmsType.meta.copyWith(color: t.hMute, fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SmStepBar(
            total: 9,
            height: 6,
            semanticLabel: 'Step ${mi + 1} of 9',
            colorAt: (i) {
              if (view.reopened) return i < 7 ? t.hRing : (i == 7 ? t.bad : t.hTint);
              return i < mi ? t.hRing : (i == mi ? t.hAcc : t.hTint);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final l in const ['Reported', 'Confirmed'])
                Text(l, style: BmsType.caption.copyWith(fontSize: 11, color: t.hMute)),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Porter1 · C1 · Bay 4" row → Bay control.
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

/// Question / door / reopened banners.
class CaseBannerView extends StatelessWidget {
  const CaseBannerView({super.key, required this.banner, required this.onReply, required this.onOpenDoor});
  final CaseBanner banner;
  final VoidCallback onReply;
  final VoidCallback onOpenDoor;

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
        person(SmFormat.initials(from), false, t.surf, '$from asks${at(time)}', '“$text”'),
        SmPrimaryButton.compact(label: 'Reply to $from', icon: BmsIcons.msg, height: 44, onPressed: onReply),
      ]),
      DoorBanner(:final engineer, :final asset, at: final time) => _box(t.chip, [
        person(SmFormat.initials(engineer), true, null, '$engineer asks${at(time)}', '“Please open the $asset door.”'),
        SmPrimaryButton.compact(label: 'Open the door', icon: BmsIcons.latch, height: 44, onPressed: onOpenDoor),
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
                      '${card.name} · Engineer',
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
