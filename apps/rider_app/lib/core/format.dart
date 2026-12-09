import 'package:bms_core/bms_core.dart';

/// Rider copy formatting ("Today, 6:12 PM", "25 Nov 2026 · 6:12 PM", "14:32").
abstract final class RiderFormat {
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  static String time12(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${BmsFormat.two(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  static String dayMonth(DateTime t) => '${t.day} ${_months[t.month - 1]}';

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// "Today", "Yesterday" or "21 Nov".
  static String day(DateTime t, DateTime now) {
    if (_sameDay(t, now)) return 'Today';
    if (_sameDay(t, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    return dayMonth(t);
  }

  /// "Today, 6:12 PM" / "Yesterday" / "21 Nov" (time only for today).
  static String dayTime(DateTime t, DateTime now) {
    final d = day(t, now);
    return d == 'Today' ? '$d, ${time12(t)}' : d;
  }

  /// "Today · 6:12 PM" / "23 Nov · 7:15 PM".
  static String dayDotTime(DateTime t, DateTime now) => '${day(t, now)} · ${time12(t)}';

  /// "25 Nov 2026 · 6:12 PM".
  static String dateLong(DateTime t) => '${dayMonth(t)} ${t.year} · ${time12(t)}';

  /// Countdown "M:SS" (artifact "14:32").
  static String countdown(Duration d) {
    final s = d.inSeconds.clamp(0, 359999);
    return '${s ~/ 60}:${BmsFormat.two(s % 60)}';
  }

  /// "1h 40m" / "18m".
  static String hoursMinutes(Duration d) =>
      d.inHours > 0 ? '${d.inHours}h ${BmsFormat.two(d.inMinutes % 60)}m' : '${d.inMinutes}m';

  static String greeting(DateTime now) => switch (now.hour) {
    < 12 => 'Good morning',
    < 17 => 'Good afternoon',
    _ => 'Good evening',
  };

  /// Signed rupee amount with the artifact's U+2212 minus ("+₹500", "−₹64").
  static String signedInr(num amount) => amount >= 0 ? '+${BmsFormat.inr(amount)}' : BmsFormat.inr(amount);

  /// "1.2 kg"
  static String kg(double v) => '${v.toStringAsFixed(1)} kg';
}
