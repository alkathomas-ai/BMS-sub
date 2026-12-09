import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

enum ActivityKind { swaps, faults, commands }

class ActivityItem {
  const ActivityItem({
    required this.kind,
    required this.at,
    required this.title,
    required this.sub,
    required this.icon,
    required this.tone,
  });

  final ActivityKind kind;
  final DateTime at;
  final String title;
  final String sub;
  final String icon;
  final BmsTone tone;
}

/// Station activity feed (swaps, faults, commands), newest first.
List<ActivityItem> stationActivity({
  required List<SwapRecord> swaps,
  required List<Alert> alerts,
  required List<DeviceCommand> commands,
}) {
  String bay(String? cab, int? n) => cab == null || n == null ? '' : ' · $cab Bay $n';
  final items = <ActivityItem>[
    for (final s in swaps)
      switch (s.status) {
        SwapStatus.completed => ActivityItem(
          kind: ActivityKind.swaps,
          at: s.at,
          title: 'Swap completed${s.bayLabel == null ? '' : ' · ${s.bayLabel!.replaceAll(' · ', ' ')}'}',
          sub: [BmsFormat.hm(s.at), s.vehicle, if (s.amount > 0) BmsFormat.inr(s.amount)].join(' · '),
          icon: BmsIcons.cycle,
          tone: BmsTone.ok,
        ),
        SwapStatus.rejected => ActivityItem(
          kind: ActivityKind.swaps,
          at: s.at,
          title: 'Swap rejected${s.reason == null ? '' : ' · ${s.reason!.toLowerCase()}'}',
          sub: '${BmsFormat.hm(s.at)} · ${s.vehicle}',
          icon: BmsIcons.close,
          tone: BmsTone.warn,
        ),
        SwapStatus.interrupted => ActivityItem(
          kind: ActivityKind.swaps,
          at: s.at,
          title: 'Swap interrupted${s.reason == null ? '' : ' · ${s.reason!.toLowerCase()}'}',
          sub: '${BmsFormat.hm(s.at)} · ${s.vehicle}',
          icon: BmsIcons.alert,
          tone: BmsTone.bad,
        ),
      },
    for (final a in alerts)
      ActivityItem(
        kind: ActivityKind.faults,
        at: a.raisedAt,
        title: '${a.code == null ? a.title : '${a.code} ${a.title.toLowerCase()}'}${bay(a.cabinetId, a.bayNumber)}',
        sub: [
          BmsFormat.hm(a.raisedAt),
          if (a.workOrderId != null)
            a.workOrderId!
          else if (a.issueId != null)
            'reported'
          else if (a.resolved)
            'resolved'
          else
            'not reported yet',
        ].join(' · '),
        icon: BmsIcons.byKey[FaultCatalog.iconFor(a.title)] ?? BmsIcons.alert,
        tone: a.resolved ? BmsTone.mute : BmsTone.bad,
      ),
    for (final c in commands)
      ActivityItem(
        kind: ActivityKind.commands,
        at: c.issuedAt,
        title: '${c.type.label}${bay(c.cabinetId, c.bayNumber)}',
        sub:
            '${BmsFormat.hm(c.issuedAt)} · by you · ${c.status == CommandStatus.acknowledged ? 'acknowledged' : c.status.name}',
        icon: switch (c.type) {
          CommandType.openDoor || CommandType.remoteReleaseDoor => BmsIcons.latch,
          CommandType.lockOut => BmsIcons.lock,
          CommandType.returnToService || CommandType.releaseHold => BmsIcons.check,
          CommandType.hold => BmsIcons.clock,
          _ => BmsIcons.wrench,
        },
        tone: BmsTone.info,
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
  return items;
}
