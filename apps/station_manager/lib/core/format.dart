import 'package:bms_core/bms_core.dart';

/// App-local display formatters that `BmsFormat` does not cover yet.
abstract final class SmFormat {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// `+919847066120` → `+91 98470 66120`.
  static String phone(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) return '+91 ${d.substring(2, 7)} ${d.substring(7)}';
    if (d.length == 10) return '+91 ${d.substring(0, 5)} ${d.substring(5)}';
    return raw;
  }

  /// `tel:` URI for a phone number.
  static String tel(String raw) => 'tel:+${raw.replaceAll(RegExp(r'\D'), '')}';

  /// `Mon 30 Nov`.
  static String dayMonth(DateTime t) => '${_days[t.weekday - 1]} ${t.day} ${_months[t.month - 1]}';

  /// `26 Nov`.
  static String shortDate(DateTime t) => '${t.day} ${_months[t.month - 1]}';

  /// `Mon 4:10 PM`.
  static String dayTime(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '${_days[t.weekday - 1]} $h:${BmsFormat.two(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  /// `today 11:30`, `yesterday`, `26 Nov`.
  static String relativeDay(DateTime t, DateTime now) {
    final d0 = DateTime(now.year, now.month, now.day);
    final d1 = DateTime(t.year, t.month, t.day);
    final diff = d0.difference(d1).inDays;
    if (diff == 0) return 'today ${BmsFormat.hm(t)}';
    if (diff == 1) return 'yesterday';
    return shortDate(t);
  }

  /// Greeting for the hour of day.
  static String greeting(DateTime now) => now.hour < 12
      ? 'Good morning'
      : now.hour < 17
      ? 'Good afternoon'
      : 'Good evening';

  /// Initials from a display name (`Riya Nair` → `RN`, `Vikram` → `VI`).
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// `1 pack` / `4 packs`.
  static String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

  /// `61 °C` (the designs put a space before the unit).
  static String celsius(num v) => '${v.round()} °C';
}
