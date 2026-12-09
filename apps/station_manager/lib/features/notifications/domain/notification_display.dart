import 'package:bms_models/bms_models.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../app/routes.dart';

/// Icon key for a notification row (artifact Notifications list).
String notificationIcon(AppNotification n) {
  final t = n.title.toLowerCase();
  switch (n.kind) {
    case NotificationKind.workOrder:
      if (t.contains('confirm') || t.contains('closed') || t.contains('fixed')) return BmsIcons.shield;
      if (t.contains('resolved') || t.contains('repair done')) return BmsIcons.check;
      if (t.contains('on site')) return BmsIcons.pin;
      if (t.contains('on the way')) return BmsIcons.nav;
      if (t.contains('asked')) return BmsIcons.msg;
      if (t.contains('opened') || t.contains('needs')) return BmsIcons.latch;
      if (t.contains('assigned')) return BmsIcons.user;
      if (t.contains('escalated') || t.contains('overdue')) return BmsIcons.clock;
      return BmsIcons.wo;
    case NotificationKind.alert:
      if (t.contains('offline')) return BmsIcons.signal;
      if (t.contains('temperature')) return BmsIcons.temp;
      if (t.contains('overdue')) return BmsIcons.clock;
      return BmsIcons.alert;
    case NotificationKind.inventory:
      if (t.contains('on its way')) return BmsIcons.truck;
      if (t.contains('approved')) return BmsIcons.check;
      return BmsIcons.box;
    case NotificationKind.swap || NotificationKind.account || NotificationKind.system:
      return BmsIcons.bell;
  }
}

/// Where a notification opens in this app, or null if it has no target here.
/// Returns `(location, isTab)`: tab roots are opened with `go`, details with `push`.
(String, bool)? notificationTarget(AppNotification n) {
  final link = n.deepLink;
  if (link == null || link.isEmpty) return null;
  final path = Uri.parse(link).path;
  if (Routes.tabRoots.contains(path)) return (path, true);
  final seg = Uri.parse(path).pathSegments;
  if (seg.isEmpty) return null;
  switch (seg.first) {
    case 'work-orders' when seg.length >= 2:
      return (Routes.workOrder(seg[1]), false);
    case 'issues' when seg.length >= 2:
      return (Routes.issue(seg[1]), false);
    case 'stations' when seg.length == 2:
      return (Routes.station(seg[1]), false);
    case 'stations' when seg.length == 5 && seg[2] == 'bays':
      final bay = int.tryParse(seg[4]);
      return bay == null ? null : (Routes.bay(seg[1], seg[3], bay), false);
    case 'inventory':
      return (Routes.inventory, true);
  }
  return null;
}
