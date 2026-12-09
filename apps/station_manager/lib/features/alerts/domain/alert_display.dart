import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../core/icons.dart';
import '../../../core/tone.dart';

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
  WorkOrderStatus.onSite => w.doorRequested && !w.doorOpened ? 'On site · asked you to open the door' : 'On site',
  WorkOrderStatus.repairing => 'Repairing',
  WorkOrderStatus.onHold => 'On hold${w.holdReason == null ? '' : ' · ${w.holdReason}'}',
  WorkOrderStatus.resolved => 'Fixed · waiting for the Service Manager',
  WorkOrderStatus.closed => 'Closed · confirm the fix',
  WorkOrderStatus.confirmed => 'Confirmed by you',
  WorkOrderStatus.reopened => 'Reopened',
  WorkOrderStatus.escalated => 'Escalated to the Super Admin',
  WorkOrderStatus.cancelled => 'Cancelled',
};

/// Footer text on a read-only work-order card.
String woAssigneeText(WorkOrder w) {
  final name = w.assigneeName;
  if (name == null || w.status == WorkOrderStatus.unassigned) return 'Not assigned yet';
  return switch (w.status) {
    WorkOrderStatus.enRoute when w.etaMinutes != null => '$name · ETA ${w.etaMinutes} min',
    WorkOrderStatus.resolved || WorkOrderStatus.closed || WorkOrderStatus.confirmed => '$name · fixed',
    _ => name,
  };
}
