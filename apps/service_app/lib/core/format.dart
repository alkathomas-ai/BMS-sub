import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/widgets.dart';

/// Copy helpers matching the Service artifacts ("Due in 2 h 10 m", "1 h overdue").
abstract final class SvcFormat {
  /// `2 h 10 m`, `7 h`, `52 m`.
  static String hm(Duration d) {
    final m = d.inMinutes.abs();
    final h = m ~/ 60;
    final r = m % 60;
    if (h == 0) return '$r m';
    if (r == 0) return '$h h';
    return '$h h $r m';
  }

  /// Due text for an open work order relative to [now].
  static String due(WorkOrder wo, DateTime now) {
    final left = wo.dueAt.difference(now);
    if (left.isNegative) return '${hm(left)} overdue';
    return 'Due in ${hm(left)}';
  }

  /// Short due text without the "Due in" prefix ("2 h 10 m" / "1 h overdue").
  static String dueShort(WorkOrder wo, DateTime now) {
    final left = wo.dueAt.difference(now);
    return left.isNegative ? '${hm(left)} overdue' : hm(left);
  }

  /// Colour for a due text: overdue `t.bad`, < 3 h `t.warn`, otherwise `t.mute`.
  static Color dueColor(BmsTokens t, WorkOrder wo, DateTime now) {
    final left = wo.dueAt.difference(now);
    if (left.isNegative) return t.bad;
    if (left.inMinutes < 180) return t.warn;
    return t.mute;
  }

  /// SM list footer text per status (spec §4.3).
  static (String, Color) listFooter(BmsTokens t, WorkOrder wo, DateTime now) => switch (wo.status) {
    WorkOrderStatus.onHold => ('Needs your call', t.warn),
    WorkOrderStatus.resolved => ('Fixed in ${hm(Duration(minutes: wo.resolution?.minutes ?? 0))}', t.accText),
    WorkOrderStatus.closed || WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => (closedAgo(wo, now), t.mute),
    _ => (due(wo, now), dueColor(t, wo, now)),
  };

  static String closedAgo(WorkOrder wo, DateTime now) {
    final at = wo.events.isEmpty ? wo.createdAt : wo.events.last.at;
    final days = DateTime(now.year, now.month, now.day).difference(DateTime(at.year, at.month, at.day)).inDays;
    if (days <= 0) return 'Closed today';
    if (days == 1) return 'Closed yesterday';
    return 'Closed $days days ago';
  }

  /// `Today`, `Yesterday`, `23 Nov`.
  static String day(DateTime at, DateTime now) {
    final days = DateTime(now.year, now.month, now.day).difference(DateTime(at.year, at.month, at.day)).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return '${at.day} ${_months[at.month - 1]}';
  }

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// `09:12`, or `Yesterday` for older items.
  static String clockOrDay(DateTime at, DateTime now) {
    final d = day(at, now);
    return d == 'Today' ? BmsFormat.hm(at) : d;
  }

  /// Initials from a full name ("Riya Nair" → "RN").
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  static String first(String? name) => (name ?? '').split(' ').first;

  /// `98470 11234` → `+919847011234` dial digits.
  static String dial(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    return d.length == 10 ? '+91$d' : '+$d';
  }

  /// Greeting for the time of day.
  static String greeting(DateTime now) => now.hour < 12
      ? 'Good morning'
      : now.hour < 17
      ? 'Good afternoon'
      : 'Good evening';
}
