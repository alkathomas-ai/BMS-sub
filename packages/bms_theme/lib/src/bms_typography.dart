import 'package:flutter/painting.dart';

/// Urbanist type scale distilled from the artifacts.
/// Letter-spacing in the designs is in em; converted here at each size.
abstract final class BmsType {
  static const String family = 'Urbanist';
  static const String _pkg = 'bms_theme';

  static TextStyle _s(double size, FontWeight w, {double? height, double em = 0, FontStyle? style}) => TextStyle(
        fontFamily: family,
        package: _pkg,
        fontSize: size,
        fontWeight: w,
        height: height,
        letterSpacing: em * size,
        fontStyle: style,
      );

  /// 30/700, -0.02em — onboarding / sign-in headlines.
  static final display = _s(30, FontWeight.w700, height: 1.1, em: -0.02);

  /// 26/800 — large numeric values (SoC, balances).
  static final metric = _s(26, FontWeight.w800, height: 1.05, em: -0.02);

  /// 24/700 — screen titles.
  static final title = _s(24, FontWeight.w700, height: 1.15, em: -0.02);

  /// 18/700 — section / card titles.
  static final headline = _s(18, FontWeight.w700, height: 1.2, em: -0.01);

  /// 16/700 — list item titles.
  static final subtitle = _s(16, FontWeight.w700, height: 1.25);

  /// 15/600 — default body.
  static final body = _s(15, FontWeight.w600, height: 1.35);

  /// 14/500 — secondary body.
  static final bodySm = _s(14, FontWeight.w500, height: 1.4);

  /// 13/600 — dense rows / meta.
  static final meta = _s(13, FontWeight.w600, height: 1.3);

  /// 12/600 — captions and chip labels.
  static final caption = _s(12, FontWeight.w600, height: 1.3);

  /// 11/700 uppercase, 0.06em — eyebrows / overlines.
  static final overline = _s(11, FontWeight.w700, height: 1.2, em: 0.06);

  /// 15/700 — buttons.
  static final button = _s(15, FontWeight.w700, height: 1.2);

  /// 800 italic — Rider brand accents.
  static final brandItalic = _s(30, FontWeight.w800, height: 1.05, em: -0.02, style: FontStyle.italic);
}
