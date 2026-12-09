import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_sheet.dart';
import '../../../bay_control/domain/bay_command.dart';

/// Station controls sheet; completes with the chosen command (or null).
Future<StationCommand?> showStationControls(BuildContext context, StationMode mode) => showSmSheet<StationCommand>(
  context,
  builder: (ctx) {
    final t = ctx.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const SmSheetTitle(title: 'Station controls'),
        for (final c in StationCommand.values)
          Builder(
            builder: (_) {
              final (enabled, sub) = c.availability(mode);
              return Opacity(
                opacity: enabled ? 1 : 0.5,
                child: Semantics(
                  button: true,
                  enabled: enabled,
                  label: '${c.label}. $sub',
                  excludeSemantics: true,
                  child: Material(
                    color: t.bg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: t.line),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: enabled ? () => Navigator.of(ctx).pop(c) : null,
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          spacing: 12,
                          children: [
                            SmIconTile(
                              icon: c.icon,
                              tone: enabled ? c.tone : BmsTone.mute,
                              size: 36,
                              radius: 12,
                              iconSize: 18,
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.label,
                                    style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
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
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  },
);
