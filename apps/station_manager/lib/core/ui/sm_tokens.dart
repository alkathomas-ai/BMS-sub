import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

/// Status colours for the Station Manager redesign (brief §1). One palette
/// for batteries, bays, stations and work orders, in light and dark.
///
/// Read with `context.sm`. Tinted backgrounds are [tint] of a status colour.
@immutable
class SmTokens extends ThemeExtension<SmTokens> {
  const SmTokens({
    required this.ready,
    required this.charging,
    required this.reserved,
    required this.fault,
    required this.offline,
    required this.emptyLine,
    required this.soft,
    required this.track,
    required this.linkText,
  });

  /// Ready / healthy / done.
  final Color ready;

  /// Charging / in progress / current step.
  final Color charging;

  /// Reserved / warning / low.
  final Color reserved;

  /// Fault / critical / escalated.
  final Color fault;

  /// Offline station or bay.
  final Color offline;

  /// Dashed outline for an empty bay.
  final Color emptyLine;

  /// Soft panel (`#F4F5F1`).
  final Color soft;

  /// Inset / chart track (`#E3E6E0`).
  final Color track;

  /// Green text and "View all ›" links.
  final Color linkText;

  static const light = SmTokens(
    ready: Color(0xFF6E9A12),
    charging: Color(0xFF1F5FB8),
    reserved: Color(0xFF9A5B00),
    fault: Color(0xFFB3261E),
    offline: Color(0xFFD1D1D1),
    emptyLine: Color(0x400A0C0F), // rgba(10,12,15,0.25)
    soft: Color(0xFFF4F5F1),
    track: Color(0xFFE3E6E0),
    linkText: Color(0xFF4A6A00),
  );

  /// Dark counterparts: same hues, lifted for contrast on `#0A0C0F`.
  static const dark = SmTokens(
    ready: Color(0xFFA6D83A),
    charging: Color(0xFF8DBBFF),
    reserved: Color(0xFFFFB547),
    fault: Color(0xFFFF7A6B),
    offline: Color(0xFF5A6169),
    emptyLine: Color(0x4DFFFFFF), // 0.30
    soft: Color(0xFF181C22),
    track: Color(0xFF1D2128),
    linkText: Color(0xFFC8F560),
  );

  /// Tinted background of a status colour (~9–10% light, ~14% dark).
  Color tint(Color c, {Brightness brightness = Brightness.light}) =>
      c.withValues(alpha: brightness == Brightness.dark ? 0.14 : 0.095);

  Color forBay(BayState s) => switch (s) {
    BayState.ready => ready,
    BayState.charging => charging,
    BayState.reserved => reserved,
    BayState.faulted => fault,
    BayState.empty => emptyLine,
  };

  @override
  SmTokens copyWith() => this;

  @override
  SmTokens lerp(ThemeExtension<SmTokens>? other, double t) => t < 0.5 || other is! SmTokens ? this : other;
}

extension SmTokensContext on BuildContext {
  /// Station Manager status palette (falls back to light outside the app).
  SmTokens get sm => Theme.of(this).extension<SmTokens>() ?? SmTokens.light;

  /// [SmTokens.tint] for the current brightness.
  Color smTint(Color c) => sm.tint(c, brightness: bms.brightness);
}

/// Theme with both the shared tokens and [SmTokens] registered.
ThemeData smTheme(BmsTokens t) {
  final base = BmsTheme.build(t);
  return base.copyWith(extensions: [t, if (t.brightness == Brightness.dark) SmTokens.dark else SmTokens.light]);
}
