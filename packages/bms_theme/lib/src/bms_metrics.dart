import 'package:flutter/widgets.dart';

/// Spacing scale used across the artifacts (px → logical px 1:1 at 390 wide).
abstract final class BmsSpace {
  static const double xxs = 4;
  static const double xs = 6;
  static const double s = 8;
  static const double sm = 10;
  static const double m = 12;
  static const double ml = 14;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;

  /// Horizontal page padding used by every screen.
  static const double page = 20;

  /// Top inset for the in-screen header (artifacts use 54px incl. status bar).
  static const EdgeInsets screen = EdgeInsets.fromLTRB(20, 12, 20, 24);
}

/// Corner radii used across the artifacts.
abstract final class BmsRadius {
  static const double xs = 6;
  static const double s = 10;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 18;
  static const double xxl = 22;
  static const double hero = 28;
  static const double pill = 999;

  static BorderRadius all(double r) => BorderRadius.all(Radius.circular(r));
}

/// Sizes for touch targets and controls.
abstract final class BmsSize {
  static const double button = 56;
  static const double buttonSm = 44;
  static const double input = 56;
  static const double iconTile = 40;
  static const double navBar = 72;
  static const double minTouch = 44;
}

abstract final class BmsMotion {
  /// cubic-bezier(.16,1,.3,1) — the artifacts' standard ease-out.
  static const Curve emphasized = Cubic(0.16, 1, 0.3, 1);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 450);
  static const Duration slow = Duration(milliseconds: 900);
}
