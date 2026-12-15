import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';

import '../../../core/format.dart';
import '../../../core/ui/sm_people.dart';

/// Filter on the Work orders tab.
enum WoFilter { all, open, closed }

extension WoFilterMatch on WoFilter {
  bool matches(WorkOrder w) => switch (this) {
    WoFilter.all => true,
    WoFilter.open => w.status.isOpen,
    WoFilter.closed => !w.status.isOpen,
  };
}

/// Minutes the fix took: the engineer's logged time when there is a
/// resolution, else the time from creation to the "resolved" event. Null
/// while nothing has been fixed.
int? fixMinutes(WorkOrder w) {
  final r = w.resolution;
  if (r != null && r.minutes > 0) return r.minutes;
  final resolved = w.events.where((e) => e.status == WorkOrderStatus.resolved).firstOrNull;
  if (resolved == null) return null;
  return resolved.at.difference(w.createdAt).inMinutes;
}

/// `1h 08m`, `45m`.
String fixTimeLabel(int minutes) {
  if (minutes < 60) return '${minutes}m';
  return '${minutes ~/ 60}h ${BmsFormat.two(minutes % 60)}m';
}

/// Counts for the four tiles on the Work orders tab.
class WoStats {
  const WoStats({required this.open, required this.escalated, required this.closed, this.avgFixMinutes});

  factory WoStats.of(List<WorkOrder> list) {
    final fixes = list.map(fixMinutes).whereType<int>().toList();
    return WoStats(
      open: list.where((w) => w.status.isOpen).length,
      escalated: list.where((w) => w.status == WorkOrderStatus.escalated).length,
      closed: list.where((w) => !w.status.isOpen).length,
      // Approximate: there is no history API, so this averages the fix time
      // of the work orders currently listed (resolution minutes, or created →
      // resolved event when no resolution was logged).
      avgFixMinutes: fixes.isEmpty ? null : (fixes.reduce((a, b) => a + b) / fixes.length).round(),
    );
  }

  final int open;
  final int escalated;
  final int closed;
  final int? avgFixMinutes;

  String get avgFixLabel => avgFixMinutes == null ? '—' : fixTimeLabel(avgFixMinutes!);
}

/// `C1-B4` for a bay asset, else the short label.
String doorAssetLabel({String? cabinetId, int? bayNumber, String? fallback}) =>
    cabinetId != null && bayNumber != null ? '$cabinetId-B$bayNumber' : (fallback ?? 'Bay');

/// People named on a work order, so every name can carry its role.
class WoPeople {
  const WoPeople({required this.serviceManager, this.reporter, this.engineer});

  /// Service Manager full name.
  final String serviceManager;

  /// Station Manager who reported the issue (shown as "You").
  final String? reporter;

  /// Assigned engineer full name.
  final String? engineer;

  static bool _same(String? a, String? b) {
    if (a == null || b == null) return false;
    return SmRoles.firstName(a).toLowerCase() == SmRoles.firstName(b).toLowerCase();
  }

  /// `Riya (Engineer)`, `Vikram (Service manager)`, `You`, or the plain
  /// name when the role is unknown.
  String withRole(String name) {
    if (_same(name, reporter)) return 'You';
    if (_same(name, engineer)) return SmRoles.withRole(name, SmRoles.engineer);
    if (_same(name, serviceManager)) return SmRoles.withRole(name, SmRoles.serviceManager);
    return name;
  }
}

/// True for the old "asked you to open the door" style entries: the Station
/// Manager never opens the door (brief §4), so these are hidden.
bool isDoorRequestText(String text) {
  final t = text.toLowerCase();
  return t.contains('open the door') ||
      t.contains('asked you to open') ||
      t.contains('asked the station to open') ||
      RegExp(r'needs .* opened').hasMatch(t);
}

final _doorOpened = RegExp(
  r'door (was )?opened|opened (the )?(bay )?door|opened bay \d+ on site',
  caseSensitive: false,
);

/// True for "door opened" entries (old: "Door opened by Sneha"; new: "Riya
/// opened Bay 4 on site").
bool isDoorOpenedText(String text) => _doorOpened.hasMatch(text);

/// One row of the in-place timeline.
class WoTimelineEntry {
  const WoTimelineEntry({required this.title, required this.subtitle, required this.tone});
  final String title;
  final String subtitle;
  final BmsTone tone;
}

/// Work-order events rewritten for the Station Manager: door requests are
/// dropped, door openings are credited to the engineer, and every name
/// carries its role.
List<WoTimelineEntry> woTimeline(WorkOrder w, WoPeople people, DateTime now) {
  final eng = w.assigneeName;
  final door = doorAssetLabel(
    cabinetId: w.asset.cabinetId,
    bayNumber: w.asset.bayNumber,
    fallback: w.asset.shortLabel,
  );
  final visible = w.events.where((e) => !isDoorRequestText(e.title)).toList();
  final out = <WoTimelineEntry>[];
  for (final (i, e) in visible.indexed) {
    final raw = e.title;
    final String title;
    if (isDoorOpenedText(raw)) {
      // The engineer opens the door from the Service app once on site.
      title = '$door door opened by ${eng == null ? 'the engineer' : people.withRole(eng)}';
    } else if (raw.startsWith('Reported by')) {
      title = 'You reported it · ${w.asset.shortLabel} locked';
    } else if (RegExp(r'^(Re)?[Aa]ssigned to ').hasMatch(raw)) {
      final name = raw.substring(raw.indexOf(' to ') + 4);
      title = '${raw.substring(0, raw.indexOf(' to ') + 4)}${SmRoles.withRole(name, SmRoles.engineer)}';
    } else if (raw.startsWith('Escalated to ')) {
      title = 'Escalated to the Super admin';
    } else {
      title = raw;
    }
    final actor = e.actorName;
    final subtitle = [
      _when(e.at, now),
      if (actor != null && actor.isNotEmpty) people.withRole(actor),
      if (e.detail != null && e.detail!.isNotEmpty) e.detail!,
    ].join(' · ');
    final last = i == visible.length - 1;
    final bad =
        e.status == WorkOrderStatus.escalated ||
        e.status == WorkOrderStatus.onHold ||
        raw.startsWith('Escalated') ||
        raw.startsWith('Not fixed');
    out.add(
      WoTimelineEntry(
        title: title,
        subtitle: subtitle,
        tone: bad
            ? BmsTone.bad
            : last && w.status.isOpen
            ? BmsTone.info
            : BmsTone.ok,
      ),
    );
  }
  return out;
}

String _when(DateTime at, DateTime now) {
  final sameDay = at.year == now.year && at.month == now.month && at.day == now.day;
  return sameDay ? BmsFormat.hm(at) : '${SmFormat.shortDate(at)} ${BmsFormat.hm(at)}';
}

/// `Today 13:18`, `1 h overdue`, `14 Dec 09:00`.
String dueText(WorkOrder w, DateTime now) {
  if (w.isOverdue(now)) {
    final late = now.difference(w.dueAt);
    return late.inHours >= 1 ? '${late.inHours} h overdue' : '${late.inMinutes} min overdue';
  }
  final sameDay = w.dueAt.year == now.year && w.dueAt.month == now.month && w.dueAt.day == now.day;
  return sameDay ? 'Today ${BmsFormat.hm(w.dueAt)}' : '${SmFormat.shortDate(w.dueAt)} ${BmsFormat.hm(w.dueAt)}';
}
