import 'package:flutter/material.dart';

/// Colour tokens extracted 1:1 from the BMS UI artifacts
/// (`station-manager-v1`, `SM-UI-v1`, `RiderApp-UI-v3` — the `T.dark` /
/// `T.light` objects in every screen). Token names are kept identical to the
/// artifacts so screens can be cross-checked against the source designs.
@immutable
class BmsTokens extends ThemeExtension<BmsTokens> {
  const BmsTokens({
    required this.brightness,
    required this.bg,
    required this.surf,
    required this.surf2,
    required this.line,
    required this.line2,
    required this.text,
    required this.mute,
    required this.acc,
    required this.onAcc,
    required this.accText,
    required this.accLine,
    required this.chip,
    required this.warn,
    required this.warnBg,
    required this.bad,
    required this.badBg,
    required this.onBad,
    required this.info,
    required this.infoBg,
    required this.hero,
    required this.hText,
    required this.hMute,
    required this.hSub,
    required this.hTint,
    required this.hRing,
    required this.hAcc,
    required this.hLine,
    required this.hBar,
    required this.hSel,
    required this.hSelText,
    required this.hSelShadow,
    required this.casing,
    required this.seg,
    required this.emptySlot,
    required this.doorC,
    required this.bar,
    required this.scrim,
    required this.map,
    required this.road,
    required this.glow,
  });

  final Brightness brightness;

  /// Screen background.
  final Color bg;

  /// Card / input surface.
  final Color surf;

  /// Secondary surface (chips, tracks, muted tiles).
  final Color surf2;

  /// Hairline borders.
  final Color line;

  /// Stronger borders (focused / outlined buttons).
  final Color line2;
  final Color text;
  final Color mute;

  /// Brand lime. Always paired with [onAcc] for foreground.
  final Color acc;
  final Color onAcc;

  /// Accent used for text/icons on surfaces (lime on dark, olive on light).
  final Color accText;
  final Color accLine;

  /// Accent-tinted chip background ("ok" tone).
  final Color chip;
  final Color warn;
  final Color warnBg;
  final Color bad;
  final Color badBg;
  final Color onBad;
  final Color info;
  final Color infoBg;

  /// Hero card palette (dark slab on dark theme, white card on light).
  final Color hero;
  final Color hText;
  final Color hMute;
  final Color hSub;
  final Color hTint;
  final Color hRing;
  final Color hAcc;
  final Color hLine;
  final Color hBar;
  final Color hSel;
  final Color hSelText;
  final List<BoxShadow> hSelShadow;

  /// Battery casing illustration colour.
  final Color casing;

  /// Battery segment fill.
  final Color seg;
  final Color emptySlot;
  final Color doorC;

  /// Bottom bar background (translucent).
  final Color bar;
  final Color scrim;
  final Color map;
  final Color road;
  final Color glow;

  bool get isDark => brightness == Brightness.dark;

  static const dark = BmsTokens(
    brightness: Brightness.dark,
    bg: Color(0xFF0A0C0F),
    surf: Color(0xFF14171C),
    surf2: Color(0xFF1D2128),
    line: Color(0x14FFFFFF), // rgba(255,255,255,0.08)
    line2: Color(0x2EFFFFFF), // 0.18
    text: Color(0xFFF3F5F6),
    mute: Color(0xFF9AA3AD),
    acc: Color(0xFFC8F560),
    onAcc: Color(0xFF0A0C0F),
    accText: Color(0xFFC8F560),
    accLine: Color(0x66C8F560), // 0.4
    chip: Color(0x1FC8F560), // 0.12
    warn: Color(0xFFFFB547),
    warnBg: Color(0x1FFFB547),
    bad: Color(0xFFFF7A6B),
    badBg: Color(0x1FFF7A6B),
    onBad: Color(0xFF0A0C0F),
    info: Color(0xFF8DBBFF),
    infoBg: Color(0x1F8DBBFF),
    hero: Color(0xFF16191F),
    hText: Color(0xFFF3F5F6),
    hMute: Color(0xFFA3ABB4),
    hSub: Color(0xFFC9CFD5),
    hTint: Color(0x12FFFFFF), // 0.07
    hRing: Color(0xFFC8F560),
    hAcc: Color(0xFFC8F560),
    hLine: Color(0x00000000),
    hBar: Color(0x29FFFFFF), // 0.16
    hSel: Color(0xFFF3F5F6),
    hSelText: Color(0xFF0A0C0F),
    hSelShadow: [],
    casing: Color(0xFFC9CED3),
    seg: Color(0xFFC8F560),
    emptySlot: Color(0x4DFFFFFF), // 0.30
    doorC: Color(0x1AFFFFFF), // 0.10
    bar: Color(0xE614171C), // rgba(20,23,28,0.9)
    scrim: Color(0x8C000000), // 0.55
    map: Color(0xFF101317),
    road: Color(0xFF22272F),
    glow: Color(0x24C8F560), // 0.14
  );

  static const light = BmsTokens(
    brightness: Brightness.light,
    bg: Color(0xFFEDEFEA),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFE3E6E0),
    line: Color(0x170A0C0F), // rgba(10,12,15,0.09)
    line2: Color(0x380A0C0F), // 0.22
    text: Color(0xFF0E1013),
    mute: Color(0xFF56606B),
    acc: Color(0xFFC8F560),
    onAcc: Color(0xFF0A0C0F),
    accText: Color(0xFF4A6A00),
    accLine: Color(0x734A6A00), // 0.45
    chip: Color(0x1A4A6A00), // 0.10
    warn: Color(0xFF9A5B00),
    warnBg: Color(0x1A9A5B00),
    bad: Color(0xFFB3261E),
    badBg: Color(0x17B3261E), // 0.09
    onBad: Color(0xFFFFFFFF),
    info: Color(0xFF1F5FB8),
    infoBg: Color(0x171F5FB8),
    hero: Color(0xFFFFFFFF),
    hText: Color(0xFF0E1013),
    hMute: Color(0xFF56606B),
    hSub: Color(0xFF3E4650),
    hTint: Color(0xFFEDEFEA),
    hRing: Color(0xFF6E9A12),
    hAcc: Color(0xFF4A6A00),
    hLine: Color(0x170A0C0F),
    hBar: Color(0x240A0C0F), // 0.14
    hSel: Color(0xFFFFFFFF),
    hSelText: Color(0xFF0E1013),
    hSelShadow: [
      BoxShadow(color: Color(0x1A0A0C0F), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x140A0C0F), offset: Offset(0, 4), blurRadius: 12),
    ],
    casing: Color(0xFF2A2F37),
    seg: Color(0xFF9BCB2A),
    emptySlot: Color(0x4D0A0C0F),
    doorC: Color(0x1F0A0C0F), // 0.12
    bar: Color(0xEBFFFFFF), // 0.92
    scrim: Color(0x660A0C0F), // 0.4
    map: Color(0xFFE6E9E2),
    road: Color(0xFFFFFFFF),
    glow: Color(0x73C8F560), // 0.45
  );

  /// Returns (background, foreground) for a semantic tone, mirroring the
  /// artifacts' `tone(k)` helper.
  (Color, Color) tone(BmsTone t) => switch (t) {
        BmsTone.bad => (badBg, bad),
        BmsTone.warn => (warnBg, warn),
        BmsTone.info => (infoBg, info),
        BmsTone.ok => (chip, accText),
        BmsTone.mute => (surf2, mute),
      };

  @override
  BmsTokens copyWith({
    Color? bg,
    Color? surf,
    Color? surf2,
    Color? text,
    Color? mute,
    Color? acc,
    Color? accText,
    Color? bad,
    Color? badBg,
    Color? warn,
    Color? warnBg,
    Color? hero,
  }) =>
      BmsTokens(
        brightness: brightness,
        bg: bg ?? this.bg,
        surf: surf ?? this.surf,
        surf2: surf2 ?? this.surf2,
        line: line,
        line2: line2,
        text: text ?? this.text,
        mute: mute ?? this.mute,
        acc: acc ?? this.acc,
        onAcc: onAcc,
        accText: accText ?? this.accText,
        accLine: accLine,
        chip: chip,
        warn: warn ?? this.warn,
        warnBg: warnBg ?? this.warnBg,
        bad: bad ?? this.bad,
        badBg: badBg ?? this.badBg,
        onBad: onBad,
        info: info,
        infoBg: infoBg,
        hero: hero ?? this.hero,
        hText: hText,
        hMute: hMute,
        hSub: hSub,
        hTint: hTint,
        hRing: hRing,
        hAcc: hAcc,
        hLine: hLine,
        hBar: hBar,
        hSel: hSel,
        hSelText: hSelText,
        hSelShadow: hSelShadow,
        casing: casing,
        seg: seg,
        emptySlot: emptySlot,
        doorC: doorC,
        bar: bar,
        scrim: scrim,
        map: map,
        road: road,
        glow: glow,
      );

  @override
  BmsTokens lerp(BmsTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return BmsTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: c(bg, other.bg),
      surf: c(surf, other.surf),
      surf2: c(surf2, other.surf2),
      line: c(line, other.line),
      line2: c(line2, other.line2),
      text: c(text, other.text),
      mute: c(mute, other.mute),
      acc: c(acc, other.acc),
      onAcc: c(onAcc, other.onAcc),
      accText: c(accText, other.accText),
      accLine: c(accLine, other.accLine),
      chip: c(chip, other.chip),
      warn: c(warn, other.warn),
      warnBg: c(warnBg, other.warnBg),
      bad: c(bad, other.bad),
      badBg: c(badBg, other.badBg),
      onBad: c(onBad, other.onBad),
      info: c(info, other.info),
      infoBg: c(infoBg, other.infoBg),
      hero: c(hero, other.hero),
      hText: c(hText, other.hText),
      hMute: c(hMute, other.hMute),
      hSub: c(hSub, other.hSub),
      hTint: c(hTint, other.hTint),
      hRing: c(hRing, other.hRing),
      hAcc: c(hAcc, other.hAcc),
      hLine: c(hLine, other.hLine),
      hBar: c(hBar, other.hBar),
      hSel: c(hSel, other.hSel),
      hSelText: c(hSelText, other.hSelText),
      hSelShadow: t < 0.5 ? hSelShadow : other.hSelShadow,
      casing: c(casing, other.casing),
      seg: c(seg, other.seg),
      emptySlot: c(emptySlot, other.emptySlot),
      doorC: c(doorC, other.doorC),
      bar: c(bar, other.bar),
      scrim: c(scrim, other.scrim),
      map: c(map, other.map),
      road: c(road, other.road),
      glow: c(glow, other.glow),
    );
  }
}

/// Semantic tones used by chips, badges and status pills.
enum BmsTone { ok, warn, bad, info, mute }
