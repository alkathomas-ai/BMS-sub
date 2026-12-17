import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/painting.dart';

/// Large-type styles matching the Rider app: same Urbanist family, but
/// semibold (600) titles with tight tracking instead of bold 700/800.
/// Small text (section headers 16/700, list titles 15/700, captions) already
/// matches Rider and keeps using [BmsType].
abstract final class SmType {
  /// 28/600, −0.03em: tab-root and hero titles ("Inventory", "How can we help?").
  static final page = BmsType.title.copyWith(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.84);

  /// 22/600: sheet titles and large card titles.
  static final section = BmsType.title.copyWith(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.22);

  /// 20/600: detail-screen top bars and card headlines.
  static final header = BmsType.title.copyWith(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.2);

  /// Numbers: 600 with tight tracking (Rider SoC / balance values).
  static TextStyle metric(double size) =>
      BmsType.title.copyWith(fontSize: size, fontWeight: FontWeight.w600, height: 1, letterSpacing: -size * 0.04);

  /// Hero numbers (38+): 800, −1.1 (Rider battery sheet %).
  static TextStyle heroMetric(double size) =>
      BmsType.title.copyWith(fontSize: size, fontWeight: FontWeight.w800, height: 1, letterSpacing: -1.1);
}
