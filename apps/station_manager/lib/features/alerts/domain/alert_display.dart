import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../core/icons.dart';
import '../../../core/tone.dart';
import '../../../core/ui/sm_people.dart';
import 'wo_display.dart';

/// Fault icon picked from an alert / work-order title.
String faultIcon(String title) {
  final t = title.toLowerCase();
  if (t.contains('offline') || t.contains('heartbeat')) return SmIcons.wifiOff;
  if (t.contains('temp')) return BmsIcons.temp;
  if (t.contains('door') || t.contains('lock')) return BmsIcons.lock;
  if (t.contains('fan')) return BmsIcons.fan;
  if (t.contains('charger') || t.contains('output')) return BmsIcons.plug;
  if (t.contains('comms')) return BmsIcons.signal;
  if (t.contains('pack')) return BmsIcons.battery;
  return BmsIcons.alert;
}

/// Alert tile tone.
BmsTone alertTone(Alert a) {
  if (a.source == AlertSource.heartbeat) return BmsTone.mute;
  return switch (a.severity) {
    AlertSeverity.critical => BmsTone.bad,
    AlertSeverity.warning => BmsTone.warn,
    AlertSeverity.info => BmsTone.info,
  };
}

/// Station Manager status label for a work order (`New`, …, `Closed`).
String woStatusLabel(WorkOrderStatus s) => switch (s) {
  WorkOrderStatus.unassigned => 'New',
  WorkOrderStatus.confirmed => 'Closed',
  _ => s.label,
};

BmsTone woTone(WorkOrderStatus s) => toneOf(WorkOrderWorkflow.tone(s));

/// One-line status copy for the work-order panel on an alert.
String woPanelSub(WorkOrder w) => switch (w.status) {
  WorkOrderStatus.unassigned => 'Finding an engineer',
  WorkOrderStatus.assigned => 'Assigned · not accepted yet',
  WorkOrderStatus.accepted => 'Accepted · heading out soon',
  WorkOrderStatus.enRoute => ['On the way', if (w.etaMinutes != null) 'ETA ${w.etaMinutes} min'].join(' · '),
  // The engineer opens the door from the Service app (brief §4); the Station
  // Manager only hears that it happened.
  WorkOrderStatus.onSite => w.doorOpened ? 'On site · ${_doorOpenedBy(w)}' : 'On site',
  WorkOrderStatus.repairing => 'Repairing',
  WorkOrderStatus.onHold => 'On hold${w.holdReason == null ? '' : ' · ${w.holdReason}'}',
  WorkOrderStatus.resolved => 'Fixed · waiting for the Service Manager',
  WorkOrderStatus.closed => 'Closed · confirm the fix',
  WorkOrderStatus.confirmed => 'Confirmed by you',
  WorkOrderStatus.reopened => 'Reopened',
  WorkOrderStatus.escalated => 'Escalated to the Super Admin',
  WorkOrderStatus.cancelled => 'Cancelled',
};

String _doorOpenedBy(WorkOrder w) {
  final door = doorAssetLabel(cabinetId: w.asset.cabinetId, bayNumber: w.asset.bayNumber, fallback: 'Door');
  final eng = w.assigneeName;
  return '$door door opened by ${eng == null ? 'the engineer' : SmRoles.withRole(eng, SmRoles.engineer)}';
}

/// Footer text on a read-only work-order card: the engineer with their role.
String woAssigneeText(WorkOrder w) {
  final name = w.assigneeName;
  if (name == null || w.status == WorkOrderStatus.unassigned) return 'Not assigned yet';
  final who = '$name (${SmRoles.engineer})';
  return switch (w.status) {
    WorkOrderStatus.enRoute when w.etaMinutes != null => '$who · ETA ${w.etaMinutes} min',
    WorkOrderStatus.resolved || WorkOrderStatus.closed || WorkOrderStatus.confirmed => '$who · fixed',
    _ => who,
  };
}

/// Door alerts as the Station Manager sees them. Old "asked you to open the
/// door" alerts are hidden ([isHiddenDoorAlert]); "door opened" alerts (old
/// "Door opened by …" or new "… opened Bay 4 on site") read
/// `C1-B4 door opened by Riya (Engineer)`.
String alertTitle(Alert a, WorkOrder? w) {
  if (!isDoorOpenedText(a.title)) return a.title;
  final door = doorAssetLabel(cabinetId: a.cabinetId, bayNumber: a.bayNumber, fallback: 'Bay');
  final name = w?.assigneeName ?? RegExp(r'by (\w+)').firstMatch(a.title)?.group(1) ?? _leadingName(a.title);
  return '$door door opened by ${name == null ? 'the engineer' : SmRoles.withRole(name, SmRoles.engineer)}';
}

String? _leadingName(String title) {
  final m = RegExp(r'^([A-Z][a-z]+)\b').firstMatch(title);
  final n = m?.group(1);
  return n == null || n == 'Door' || n == 'Bay' ? null : n;
}

/// Alerts asking the Station Manager to open a door: never shown (brief §4).
bool isHiddenDoorAlert(Alert a) => isDoorRequestText(a.title) || isDoorRequestText(a.detail ?? '');
