import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_sheet.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/bay_view.dart';

/// Actions the bay ⋯ sheet can trigger (the page does the navigation and
/// commands). A null callback means the action isn't available.
class BayMoreActions {
  const BayMoreActions({
    required this.onLock,
    required this.onUnlock,
    required this.onHistory,
    required this.onMessage,
    required this.onReport,
  });
  final VoidCallback? onLock;
  final VoidCallback? onUnlock;
  final VoidCallback onHistory;
  final VoidCallback? onMessage;
  final VoidCallback onReport;
}

/// Bay ⋯ sheet (brief §3.4): bay info, Lock / Unlock bay, Bay history,
/// Message team, Report issue.
Future<void> showBayMoreSheet(BuildContext context, BayView v, BayMoreActions a) => showSmSheet<void>(
  context,
  builder: (ctx) {
    void run(VoidCallback? f) {
      Navigator.of(ctx).pop();
      f?.call();
    }

    final p = v.bay.pack;
    final sm = SmRoles.withRole(v.serviceManager, SmRoles.serviceManager);
    final eng = v.activeWorkOrder?.assigneeName;
    final locked = v.bay.lockedOut || v.fixInProgress;
    final lockSub = switch (v.screen) {
      BayScreen.charging => 'Stop charging and hold the pack',
      BayScreen.ready || BayScreen.reserved => 'Hold this pack for service',
      _ => 'Stop riders taking this pack',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SmSheetHeader(
          title: 'Bay ${v.bay.number} · ${cabinetName(v.bay.cabinetId)}',
          subtitle: '${v.station.name} · ${v.station.area.split(' · ').first}',
        ),
        _BayInfo(
          facts: [
            ('Pack ID', p?.id ?? 'No pack'),
            if (p != null) ('Pack', '${p.make} · ${p.cycles} cycles'),
            if (v.lastService != null) ('Last service', v.lastService!),
            ('Cabinet', '${v.bay.cabinetId} · ${v.station.name}'),
          ],
        ),
        if (!locked)
          SmSheetAction(
            icon: SmIcons.lockClosed,
            label: 'Lock bay',
            sub: v.offline ? 'Station is offline' : lockSub,
            enabled: a.onLock != null,
            onTap: () => run(a.onLock),
          )
        else
          SmSheetAction(
            icon: SmIcons.unlock,
            label: 'Unlock bay',
            sub: v.fixInProgress ? 'Only after the fix is confirmed' : v.returnToService.$2,
            enabled: !v.fixInProgress && a.onUnlock != null,
            onTap: () => run(a.onUnlock),
          ),
        SmSheetAction(
          icon: SmIcons.history,
          label: 'Bay history',
          sub: 'Past faults and fixes for this bay',
          onTap: () => run(a.onHistory),
        ),
        SmSheetAction(
          icon: SmIcons.chat,
          label: 'Message team',
          sub: a.onMessage == null
              ? 'Available once a fault is reported'
              : '$sm and ${eng == null ? 'the engineer' : SmRoles.withRole(eng, SmRoles.engineer)}',
          enabled: a.onMessage != null,
          onTap: () => run(a.onMessage),
        ),
        SmSheetAction(
          icon: BmsIcons.flag,
          label: 'Report issue',
          sub: 'Lock the bay and raise a work order',
          danger: true,
          onTap: () => run(a.onReport),
        ),
      ],
    );
  },
);

/// 2-column facts grid on the soft panel.
class _BayInfo extends StatelessWidget {
  const _BayInfo({required this.facts});
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final rows = <Widget>[];
    for (var i = 0; i < facts.length; i += 2) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: _fact(t, facts[i])),
            Expanded(child: i + 1 < facts.length ? _fact(t, facts[i + 1]) : const SizedBox.shrink()),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: context.sm.soft, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Bay info',
            style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
          ),
          ...rows,
        ],
      ),
    );
  }

  Widget _fact(BmsTokens t, (String, String) f) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(f.$1, style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
      Text(
        f.$2,
        style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w700),
      ),
    ],
  );
}
