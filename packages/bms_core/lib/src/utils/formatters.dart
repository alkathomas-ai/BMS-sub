/// Formatting helpers matching the copy used in the BMS designs
/// ("09:12", "4 min ago", "₹1,240", "12.4 km").
abstract final class BmsFormat {
  static String two(int n) => n.toString().padLeft(2, '0');

  /// 24h clock, e.g. `09:12`.
  static String hm(DateTime t) => '${two(t.hour)}:${two(t.minute)}';

  /// `mm:ss` countdown.
  static String mmss(Duration d) {
    final s = d.inSeconds.clamp(0, 359999);
    return '${two(s ~/ 60)}:${two(s % 60)}';
  }

  /// Relative time, e.g. `now`, `4 min ago`, `2 h ago`, `3 d ago`.
  static String ago(DateTime t, DateTime now) {
    final d = now.difference(t);
    if (d.inSeconds < 60) return 'now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }

  /// Duration as `1 h 05 min` / `18 min`.
  static String duration(Duration d) {
    if (d.inHours > 0) return '${d.inHours} h ${two(d.inMinutes % 60)} min';
    return '${d.inMinutes} min';
  }

  /// Indian rupee with lakh grouping, e.g. `₹1,24,500` / `₹49.50`.
  static String inr(num amount, {bool decimals = false}) {
    final neg = amount < 0;
    final fixed = amount.abs().toStringAsFixed(decimals ? 2 : 0);
    final parts = fixed.split('.');
    var whole = parts[0];
    if (whole.length > 3) {
      final last3 = whole.substring(whole.length - 3);
      var rest = whole.substring(0, whole.length - 3);
      final groups = <String>[];
      while (rest.length > 2) {
        groups.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) groups.insert(0, rest);
      whole = '${groups.join(',')},$last3';
    }
    return '${neg ? '−' : ''}₹$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  static String km(double km) => km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';

  static String percent(num v) => '${v.round()}%';

  static String celsius(num v) => '${v.toStringAsFixed(v % 1 == 0 ? 0 : 1)}°C';
}
