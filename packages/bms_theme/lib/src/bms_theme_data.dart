import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bms_metrics.dart';
import 'bms_tokens.dart';
import 'bms_typography.dart';

/// Builds Material [ThemeData] from [BmsTokens]. Material widgets are only
/// used as infrastructure; visuals are driven by the tokens so the apps keep
/// the artifact look instead of stock Material.
abstract final class BmsTheme {
  static ThemeData light({BmsTokens tokens = BmsTokens.light}) => build(tokens);
  static ThemeData dark({BmsTokens tokens = BmsTokens.dark}) => build(tokens);

  static ThemeData build(BmsTokens t) {
    final scheme = ColorScheme(
      brightness: t.brightness,
      primary: t.acc,
      onPrimary: t.onAcc,
      secondary: t.accText,
      onSecondary: t.bg,
      error: t.bad,
      onError: t.onBad,
      surface: t.surf,
      onSurface: t.text,
      surfaceContainerHighest: t.surf2,
      outline: t.line2,
      outlineVariant: t.line,
    );
    final textTheme = TextTheme(
      displaySmall: BmsType.display,
      headlineSmall: BmsType.title,
      titleLarge: BmsType.headline,
      titleMedium: BmsType.subtitle,
      bodyLarge: BmsType.body,
      bodyMedium: BmsType.bodySm,
      bodySmall: BmsType.caption,
      labelLarge: BmsType.button,
      labelMedium: BmsType.meta,
      labelSmall: BmsType.overline,
    ).apply(bodyColor: t.text, displayColor: t.text, fontFamily: BmsType.family, package: 'bms_theme');

    final shape = RoundedRectangleBorder(borderRadius: BmsRadius.all(BmsRadius.l));
    return ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      canvasColor: t.bg,
      fontFamily: BmsType.family,
      package: 'bms_theme',
      textTheme: textTheme,
      extensions: [t],
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: t.bg,
        foregroundColor: t.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: BmsType.headline.copyWith(color: t.text),
        systemOverlayStyle: t.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(color: t.surf, elevation: 0, margin: EdgeInsets.zero, shape: shape),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surf,
        hintStyle: BmsType.body.copyWith(color: t.mute),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BmsRadius.all(BmsRadius.l),
          borderSide: BorderSide(color: t.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BmsRadius.all(BmsRadius.l),
          borderSide: BorderSide(color: t.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BmsRadius.all(BmsRadius.l),
          borderSide: BorderSide(color: t.accLine, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BmsRadius.all(BmsRadius.l),
          borderSide: BorderSide(color: t.bad),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BmsRadius.all(BmsRadius.l),
          borderSide: BorderSide(color: t.bad, width: 1.5),
        ),
        errorStyle: BmsType.caption.copyWith(color: t.bad),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.bg,
        modalBackgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(BmsRadius.hero))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surf,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BmsRadius.all(BmsRadius.xxl)),
        titleTextStyle: BmsType.headline.copyWith(color: t.text),
        contentTextStyle: BmsType.bodySm.copyWith(color: t.mute),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.isDark ? t.surf2 : t.text,
        contentTextStyle: BmsType.meta.copyWith(color: t.isDark ? t.text : t.bg),
        shape: RoundedRectangleBorder(borderRadius: BmsRadius.all(BmsRadius.m)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: t.accText, linearTrackColor: t.surf2),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? t.onAcc : t.mute),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? t.acc : t.surf2),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? t.acc : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(t.onAcc),
        side: BorderSide(color: t.line2, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BmsRadius.all(BmsRadius.xs)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
    );
  }
}

/// Convenience accessors: `context.bms` → tokens.
extension BmsThemeContext on BuildContext {
  BmsTokens get bms => Theme.of(this).extension<BmsTokens>() ?? BmsTokens.light;
}
