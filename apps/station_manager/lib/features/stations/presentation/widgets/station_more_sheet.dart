import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/sm_sheet.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../bay_control/domain/bay_command.dart';

/// What the user picked in the station ⋯ sheet.
enum StationMoreAction { call, maps, history, lockAll, controls }

/// Station ⋯ "More options" sheet (brief §3.3): info card + actions.
/// Completes with the chosen action; the page runs it.
Future<StationMoreAction?> showStationMoreSheet(BuildContext context, Station station, {String? sitePhone}) =>
    showSmSheet<StationMoreAction>(
      context,
      builder: (ctx) => _StationMoreBody(station: station, sitePhone: sitePhone),
    );

/// The station-level "lock all bays" command for the current mode: maintenance
/// on (stops all swaps) or off again. Null while the station is offline.
StationCommand? lockAllCommand(StationMode mode) => switch (mode) {
  StationMode.online => StationCommand.maintenanceOn,
  StationMode.maintenance => StationCommand.maintenanceOff,
  StationMode.offline => null,
};

class _StationMoreBody extends StatelessWidget {
  const _StationMoreBody({required this.station, required this.sitePhone});
  final Station station;
  final String? sitePhone;

  @override
  Widget build(BuildContext context) {
    final s = station;
    void pick(StationMoreAction a) => Navigator.of(context).pop(a);
    final lock = lockAllCommand(s.mode);
    final bays = s.bays.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SmSheetHeader(title: s.name, subtitle: s.area),
        _InfoCard(
          facts: [
            ('Address', s.area),
            (
              'Status',
              switch (s.mode) {
                StationMode.online => 'Online',
                StationMode.maintenance => 'Maintenance',
                StationMode.offline => 'Offline',
              },
            ),
            ('Cabinets', '${s.cabinets.length} · $bays ${bays == 1 ? 'bay' : 'bays'}'),
            ('Chargers', s.chargers.isEmpty ? 'None' : s.chargers.map((c) => c.name).join(', ')),
          ],
        ),
        SmSheetAction(
          icon: SmIcons.callPhone,
          label: 'Call the site',
          sub: sitePhone == null ? 'No site phone on file' : 'Site phone on file',
          enabled: sitePhone != null,
          onTap: () => pick(StationMoreAction.call),
        ),
        SmSheetAction(
          icon: SmIcons.map,
          label: 'Open in Maps',
          sub: s.lat != null && s.lng != null ? 'Copies the location for your maps app' : 'Copies the address',
          onTap: () => pick(StationMoreAction.maps),
        ),
        SmSheetAction(
          icon: SmIcons.history,
          label: 'Station history',
          sub: 'All work orders for ${s.name}',
          onTap: () => pick(StationMoreAction.history),
        ),
        SmSheetAction(
          icon: SmIcons.wrenchTool,
          label: 'Station controls',
          sub: 'Maintenance, take offline, bring online',
          onTap: () => pick(StationMoreAction.controls),
        ),
        SmSheetAction(
          icon: lock == StationCommand.maintenanceOff ? SmIcons.unlock : BmsIcons.lock,
          label: lock == StationCommand.maintenanceOff ? 'Unlock all bays' : 'Lock all bays',
          sub: switch (lock) {
            StationCommand.maintenanceOn => 'Stops all swaps at this station',
            StationCommand.maintenanceOff => 'Riders can swap here again',
            _ => 'Station is offline',
          },
          danger: lock == StationCommand.maintenanceOn,
          enabled: lock != null,
          onTap: () => pick(StationMoreAction.lockAll),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.facts});
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget fact((String, String) f) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(f.$1, style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
        Text(
          f.$2,
          style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: context.sm.soft, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 6,
            children: [
              BmsIcon(SmIcons.info, size: 15, color: t.mute, strokeWidth: 2),
              Text(
                'Station info',
                style: BmsType.caption.copyWith(color: t.mute, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          for (var i = 0; i < facts.length; i += 2)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: fact(facts[i])),
                Expanded(child: i + 1 < facts.length ? fact(facts[i + 1]) : const SizedBox.shrink()),
              ],
            ),
        ],
      ),
    );
  }
}
