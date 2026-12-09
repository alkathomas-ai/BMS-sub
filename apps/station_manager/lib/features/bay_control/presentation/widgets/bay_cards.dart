import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../domain/bay_command.dart';
import '../../domain/bay_view.dart';

/// "Station is offline" banner (role alert).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.stationName});
  final String stationName;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final style = BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w500, height: 1.4);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
        child: Row(
          spacing: 12,
          children: [
            BmsIcon(SmIcons.wifiOff, size: 20, color: t.text, strokeWidth: 1.9),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Station is offline. ',
                      style: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: 'Controls are off until $stationName sends a heartbeat again.'),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fault card with linked issue / work order row and "Report this fault".
class FaultCard extends StatelessWidget {
  const FaultCard({super.key, required this.view, required this.onOpenCase, required this.onReport});
  final BayView view;
  final VoidCallback onOpenCase;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = view.activeWorkOrder;
    final issue = view.openIssue;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              SmIconTile(
                icon: BmsIcons.byKey[FaultCatalog.iconFor(view.faultName)] ?? BmsIcons.wrench,
                size: 44,
                radius: 14,
                iconSize: 22,
                background: t.surf,
                foreground: t.bad,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      view.faultTitle,
                      style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      view.faultSub,
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (wo != null)
            _LinkedRow(
              initials: wo.assigneeName == null ? '–' : SmFormat.initials(wo.assigneeName!),
              accent: true,
              title: '${wo.id} · ${wo.assigneeName ?? 'Unassigned'}',
              copy: workOrderRowCopy(wo, view.serviceManager, view.closedAt),
              onTap: onOpenCase,
            )
          else if (issue != null)
            _LinkedRow(
              initials: SmFormat.initials(view.serviceManager),
              accent: false,
              title: '${issue.id} · Issue sent',
              copy: issueRowCopy(issue, view.serviceManager),
              onTap: onOpenCase,
            ),
          if (view.canReport)
            SmPrimaryButton.compact(label: 'Report this fault', icon: BmsIcons.wo, onPressed: onReport),
        ],
      ),
    );
  }
}

class _LinkedRow extends StatelessWidget {
  const _LinkedRow({
    required this.initials,
    required this.accent,
    required this.title,
    required this.copy,
    required this.onTap,
  });
  final String initials;
  final bool accent;
  final String title;
  final (String, String, BmsTone) copy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (sub, tag, tone) = copy;
    return BmsTap(
      onTap: onTap,
      radius: 14,
      color: t.surf,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      semanticLabel: '$title. $sub. $tag',
      child: Row(
        spacing: 10,
        children: [
          SmAvatar(initials, size: 32, accent: accent, fontSize: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
                Text(
                  sub,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          SmTag(label: tag, tone: tone),
        ],
      ),
    );
  }
}

/// Engineer asks to open the door (A10).
class DoorRequestCard extends StatelessWidget {
  const DoorRequestCard({super.key, required this.engineer, required this.at, required this.onOpen});
  final String engineer;
  final DateTime? at;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final first = engineer.split(' ').first;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 12,
              children: [
                SmAvatar(SmFormat.initials(engineer), size: 34, accent: true, fontSize: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        '$first asks${at == null ? '' : ' · ${BmsFormat.hm(at!)}'}',
                        style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '“Please open this bay’s door.”',
                        style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SmPrimaryButton.compact(label: 'Open the door for $first', icon: BmsIcons.latch, onPressed: onOpen),
          ],
        ),
      ),
    );
  }
}

/// Closed / back-in-service note.
class ServiceNote extends StatelessWidget {
  const ServiceNote({super.key, required this.title, required this.sub, this.onTap});
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      liveRegion: true,
      child: BmsTap(
        onTap: onTap,
        radius: 18,
        color: t.chip,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            SmIconTile(
              icon: BmsIcons.shield,
              size: 44,
              radius: 14,
              iconSize: 22,
              background: t.surf,
              foreground: t.accText,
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
                    sub,
                    style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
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

/// 2-column grid of command buttons.
class ControlsGrid extends StatelessWidget {
  const ControlsGrid({super.key, required this.view, required this.onCommand});
  final BayView view;
  final ValueChanged<BayCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final controls = view.mode.controls;
    final rows = <Widget>[];
    for (var i = 0; i < controls.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Expanded(
                child: _ControlButton(command: controls[i], view: view, onTap: onCommand),
              ),
              Expanded(
                child: i + 1 < controls.length
                    ? _ControlButton(command: controls[i + 1], view: view, onTap: onCommand)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(spacing: 8, children: rows);
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.command, required this.view, required this.onTap});
  final BayCommand command;
  final BayView view;
  final ValueChanged<BayCommand> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final enabled = view.enabled(command);
    final sub = view.subFor(command);
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: '${command.label}. $sub',
        excludeSemantics: true,
        child: BmsTap(
          onTap: enabled ? () => onTap(command) : null,
          radius: 18,
          color: t.surf,
          border: Border.all(color: t.line),
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 8,
              children: [
                SmIconTile(
                  icon: command.icon,
                  tone: enabled ? command.tone : BmsTone.mute,
                  size: 36,
                  radius: 12,
                  iconSize: 18,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      command.label,
                      style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      sub,
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
