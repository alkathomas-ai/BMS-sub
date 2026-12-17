import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

/// Rider-only colour tokens from `design/artifacts/rider_app` (spec §5.2) that
/// the shared [BmsTokens] does not carry: map layers, sheets, cabinet and bay
/// illustration colours, splash brand colours and the full-screen map card.
@immutable
class RiderTokens extends ThemeExtension<RiderTokens> {
  const RiderTokens({
    required this.lineStrong,
    required this.surf2s,
    required this.warnFill,
    required this.critText,
    required this.critSoft,
    required this.fault,
    required this.okBg,
    required this.heroCard,
    required this.heroLine,
    required this.heroText,
    required this.heroMute,
    required this.heroAcc,
    required this.barSoft,
    required this.stack1,
    required this.stack2,
    required this.bar,
    required this.sheet,
    required this.ped,
    required this.pedRim,
    required this.spot,
    required this.ghost,
    required this.btn,
    required this.btnText,
    required this.logoGo,
    required this.glow,
    required this.halo,
    required this.ringTrack,
    required this.noteIcon,
    required this.casing,
    required this.chargeFill,
    required this.resv,
    required this.resvInk,
    required this.emptyLine,
    required this.emptySlot,
    required this.pill,
    required this.track,
    required this.frame,
    required this.door,
    required this.slot,
    required this.seg,
    required this.doorC,
    required this.body,
    required this.bay,
    required this.map,
    required this.roadMajor,
    required this.roadCase,
    required this.water,
    required this.park,
    required this.block,
    required this.metroLabel,
    required this.areaLabel,
    required this.roadLabel,
    required this.waterLabel,
    required this.poiLabel,
    required this.hubBg,
    required this.hubText,
    required this.hubMute,
    required this.mkBg,
    required this.chipOn,
    required this.chipOnText,
    required this.card,
    required this.cardText,
    required this.cardMute,
    required this.cardTint,
    required this.cardAcc,
  });

  final Color lineStrong;
  final Color surf2s;
  final Color warnFill;
  final Color critText;
  final Color critSoft;

  /// Bay "fault" colour on Station detail (kept distinct per spec §5.2).
  final Color fault;
  final Color okBg;

  /// Impact CO₂ card (white card on light, dark slab on dark).
  final Color heroCard;
  final Color heroLine;
  final Color heroText;
  final Color heroMute;
  final Color heroAcc;
  final Color barSoft;
  final Color stack1;
  final Color stack2;
  final Color bar;
  final Color sheet;
  final Color ped;
  final Color pedRim;
  final Color spot;
  final Color ghost;
  final Color btn;
  final Color btnText;
  final Color logoGo;
  final Color glow;
  final Color halo;
  final Color ringTrack;
  final Color noteIcon;
  final Color casing;
  final Color chargeFill;
  final Color resv;
  final Color resvInk;
  final Color emptyLine;
  final Color emptySlot;
  final Color pill;
  final Color track;
  final Color frame;
  final Color door;
  final Color slot;
  final Color seg;
  final Color doorC;
  final Color body;
  final Color bay;
  final Color map;
  final Color roadMajor;
  final Color roadCase;
  final Color water;
  final Color park;
  final Color block;
  final Color metroLabel;
  final Color areaLabel;
  final Color roadLabel;
  final Color waterLabel;
  final Color poiLabel;
  final Color hubBg;
  final Color hubText;
  final Color hubMute;
  final Color mkBg;
  final Color chipOn;
  final Color chipOnText;
  final Color card;
  final Color cardText;
  final Color cardMute;
  final Color cardTint;
  final Color cardAcc;

  static const dark = RiderTokens(
    lineStrong: Color(0x33FFFFFF),
    surf2s: Color(0xFF1A1E24),
    warnFill: Color(0xFFFFB547),
    critText: Color(0xFFFF6B6B),
    critSoft: Color(0x59FF6B6B),
    fault: Color(0xFFFF6B6B),
    okBg: Color(0x1AC8F560),
    heroCard: Color(0xFF16191F),
    heroLine: Color(0x00000000),
    heroText: Color(0xFFF3F5F6),
    heroMute: Color(0xFFA3ABB4),
    heroAcc: Color(0xFFC8F560),
    barSoft: Color(0x47C8F560),
    stack1: Color(0xFF111418),
    stack2: Color(0xFF0E1114),
    bar: Color(0xE014171C),
    sheet: Color(0xFF111418),
    ped: Color(0xFF1D2128),
    pedRim: Color(0x1FFFFFFF),
    spot: Color(0x38D6DEE6),
    ghost: Color(0x0FFFFFFF),
    btn: Color(0xFFF3F5F6),
    btnText: Color(0xFF0A0C0F),
    logoGo: Color(0xFFC8F560),
    glow: Color(0x38C8F560),
    halo: Color(0x38C8F560),
    ringTrack: Color(0xFF1D2128),
    noteIcon: Color(0xFFFFB547),
    casing: Color(0xFFC9CED3),
    chargeFill: Color(0x59C8F560),
    resv: Color(0xFFE4E8EB),
    resvInk: Color(0xFF0A0C0F),
    emptyLine: Color(0x24FFFFFF),
    emptySlot: Color(0x57FFFFFF),
    pill: Color(0xFF2A2F37),
    track: Color(0xFF1A1E24),
    frame: Color(0xFF16191F),
    door: Color(0xFF1D2128),
    slot: Color(0x24FFFFFF),
    seg: Color(0xFFC8F560),
    doorC: Color(0x1AFFFFFF),
    body: Color(0xFF1D2128),
    bay: Color(0xFF14171C),
    map: Color(0xFF101318),
    roadMajor: Color(0xFF232830),
    roadCase: Color(0xFF1A1E24),
    water: Color(0xFF0D1A24),
    park: Color(0xFF12201A),
    block: Color(0xFF171B21),
    metroLabel: Color(0xFF5DA6E8),
    areaLabel: Color(0xFF8A939D),
    roadLabel: Color(0xFF77808A),
    waterLabel: Color(0xFF5D8AA3),
    poiLabel: Color(0xFF6F9A5A),
    hubBg: Color(0xFF16191F),
    hubText: Color(0xFFF3F5F6),
    hubMute: Color(0xFF9AA3AD),
    mkBg: Color(0xFF22272F),
    chipOn: Color(0xFFF3F5F6),
    chipOnText: Color(0xFF0A0C0F),
    card: Color(0xFF16191F),
    cardText: Color(0xFFF3F5F6),
    cardMute: Color(0xFFA3ABB4),
    cardTint: Color(0x12FFFFFF),
    cardAcc: Color(0xFFC8F560),
  );

  static const light = RiderTokens(
    lineStrong: Color(0x400A0C0F),
    surf2s: Color(0xFFFFFFFF),
    warnFill: Color(0xFFE09A2E),
    critText: Color(0xFFB42727),
    critSoft: Color(0x4DD04545),
    fault: Color(0xFFD04545),
    okBg: Color(0x144A6A00),
    heroCard: Color(0xFFFFFFFF),
    heroLine: Color(0x170A0C0F),
    heroText: Color(0xFF0E1013),
    heroMute: Color(0xFF56606B),
    heroAcc: Color(0xFF4A6A00),
    barSoft: Color(0xFFE2EFBC),
    stack1: Color(0xFFF6F7F3),
    stack2: Color(0xFFFAFBF8),
    bar: Color(0xEBFFFFFF),
    sheet: Color(0xFFF7F8F5),
    ped: Color(0xFFF3F5F0),
    pedRim: Color(0x1A0A0C0F),
    spot: Color(0xE6FFFFFF),
    ghost: Color(0x0F0A0C0F),
    btn: Color(0xFF0E1013),
    btnText: Color(0xFFF3F5F6),
    logoGo: Color(0xFF4E9A12),
    glow: Color(0x406E9600),
    halo: Color(0x66AADC28),
    ringTrack: Color(0xFFE3E6E0),
    noteIcon: Color(0xFFB86E00),
    casing: Color(0xFF2A2F37),
    chargeFill: Color(0x738CBE14),
    resv: Color(0xFF2A2F37),
    resvInk: Color(0xFFFFFFFF),
    emptyLine: Color(0x240A0C0F),
    emptySlot: Color(0x4D0A0C0F),
    pill: Color(0xFFFFFFFF),
    track: Color(0xFFE3E6E0),
    frame: Color(0xFFFFFFFF),
    door: Color(0xFFF1F3EE),
    slot: Color(0x240A0C0F),
    seg: Color(0xFF9BCB2A),
    doorC: Color(0x1F0A0C0F),
    body: Color(0xFFEEF0EB),
    bay: Color(0xFFFFFFFF),
    map: Color(0xFFEEF0F2),
    roadMajor: Color(0xFFFFFFFF),
    roadCase: Color(0xFFDDE1E5),
    water: Color(0xFFCFE5F2),
    park: Color(0xFFD3EFD8),
    block: Color(0xFFE4E7EA),
    metroLabel: Color(0xFF2F7BC4),
    areaLabel: Color(0xFF5E666F),
    roadLabel: Color(0xFF7A828B),
    waterLabel: Color(0xFF4F8DB5),
    poiLabel: Color(0xFF4E9A5E),
    hubBg: Color(0xFFFFFFFF),
    hubText: Color(0xFF0E1013),
    hubMute: Color(0xFF56606B),
    mkBg: Color(0xFFFFFFFF),
    chipOn: Color(0xFF0E1013),
    chipOnText: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardText: Color(0xFF0E1013),
    cardMute: Color(0xFF56606B),
    cardTint: Color(0xFFF1F3EE),
    cardAcc: Color(0xFF4A6A00),
  );

  @override
  RiderTokens copyWith() => this;

  /// Theme switches snap at the midpoint; the token set is too large to
  /// interpolate meaningfully and the artifacts swap themes instantly.
  @override
  RiderTokens lerp(RiderTokens? other, double t) => other == null || t < 0.5 ? this : other;
}

/// Hard-coded, theme-independent colours used by the rider artifacts.
abstract final class RiderColors {
  static const lime = Color(0xFFC8F560);
  static const ink = Color(0xFF0A0C0F);
  static const nearWhite = Color(0xFFF3F5F6);
  static const cabinetBar = Color(0xFF0E1013);
  static const muteOnDark = Color(0xFFA3ABB4);
  static const amber = Color(0xFFFFB547);
  static const white = Color(0xFFFFFFFF);
  static const scrim = Color(0x8C050608);
}

/// Rider overrides of the shared tokens (spec §5.2): `crit` is the bad colour
/// (#FF7A7A dark / #B42727 light) and the light theme uses a dark hero slab.
abstract final class RiderTheme {
  static final BmsTokens darkTokens = BmsTokens.dark.copyWith(
    bad: const Color(0xFFFF7A7A),
    badBg: const Color(0x1FFF6B6B),
    hero: const Color(0xFF16191F),
  );

  static final BmsTokens lightTokens = BmsTokens.light.copyWith(
    bad: const Color(0xFFB42727),
    badBg: const Color(0x14B42727),
    hero: const Color(0xFF0E1013),
  );

  static ThemeData dark() => _build(darkTokens, RiderTokens.dark);
  static ThemeData light() => _build(lightTokens, RiderTokens.light);

  static ThemeData _build(BmsTokens t, RiderTokens r) {
    final base = BmsTheme.build(t);
    return base.copyWith(
      extensions: <ThemeExtension<dynamic>>[t, r],
      // Rider type runs one step heavier than the shared scale; BmsButton reads
      // its label weight from labelLarge.
      textTheme: base.textTheme.copyWith(
        labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(backgroundColor: r.sheet, modalBackgroundColor: r.sheet),
    );
  }
}

extension RiderThemeContext on BuildContext {
  RiderTokens get rider => Theme.of(this).extension<RiderTokens>() ?? RiderTokens.light;
}
