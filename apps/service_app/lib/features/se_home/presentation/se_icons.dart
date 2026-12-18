import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/painting.dart';

/// Inline icon paths used by the v2 Service Engineer screens that are not in
/// [BmsIcons] (copied from the SM-UI-v2 artifacts).
abstract final class SeIcons {
  static const String works =
      'M9 4h6M8 4H6a1 1 0 0 0-1 1v15a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V5a1 1 0 0 0-1-1h-2M9 11h6M9 15h4';
  static const String fix = 'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.6 2.6-2.4-.6-.6-2.4z';
  static const String battery = 'M3 8h16v8H3zM21 11v2M7 11v2M11 11v2';
  static const String pinDrop =
      'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z';
  static const String van =
      'M2 7h11v9H2zM13 10h5l4 3v3h-9M6 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM18 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4z';
  static const String clockFace = 'M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z';
  static const String hourglass = 'M6 3h12M6 21h12M7 3v4l5 5-5 5v4M17 3v4l-5 5 5 5v4';
  static const String calendar = 'M8 3v4M16 3v4M4 9h16M5 5h14v15H5z';
  static const String done = 'M5 12l5 5 9-10';
  static const String mic = 'M12 3a3 3 0 0 0-3 3v6a3 3 0 0 0 6 0V6a3 3 0 0 0-3-3zM5 11a7 7 0 0 0 14 0M12 18v3';
  static const String upload = 'M12 16V4M7 9l5-5 5 5M4 20h16';
  static const String swap = 'M4 9h13l-3-3M20 15H7l3 3';
  static const String thermo = 'M14 14.8V5a2 2 0 0 0-4 0v9.8a4 4 0 1 0 4 0z';
  static const String build = 'M4 20V8l8-5 8 5v12M9 20v-6h6v6';
  static const String screen = 'M3 4h18v12H3zM8 20h8M12 16v4';
}

/// The artifacts' `soft` surface (a touch lighter than `bg` on light, between
/// `surf` and `bg` on dark).
Color seSoft(BmsTokens t) => t.isDark ? const Color(0xFF1A1E24) : const Color(0xFFF3F5F0);
