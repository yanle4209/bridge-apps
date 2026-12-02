import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Temas claro y oscuro de Factura Rápida, construidos sobre [AppPalette].
///
/// Contraste verificado (WCAG 2.1):
///  * texto normal ≥ 4,5:1 — tinta/blanco 17,2; blanco/marrón 10,3;
///    texto claro/marrón 8,5; dorado/blanco 4,9; amarillo/marrón 6,2.
///  * bordes y controles ≥ 3:1 — dorado/blanco 3,7; amarillo oscuro/marrón 4,2.
class AppTheme {
  AppTheme._();

  /// Tema claro: fondo blanco literal, tinta oscura, acentos dorados y
  /// amarillos. Los contenedores son blancos; la separación viene de los
  /// bordes filete (`outlineVariant`).
  static ThemeData light() {
    final scheme = _lightScheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: AppPalette.goldInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: _inputDecoration(scheme),
      cardTheme: _cardTheme(
        color: scheme.surface,
        border: scheme.outlineVariant,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.goldInk,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        actionTextColor: AppPalette.yellow,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Tema oscuro: fondo `#291E01`, widgets sobre `#2E2613` y todos los
  /// textos en gris `#A6A5A4`. El amarillo queda para acentos y
  /// controles; el texto sobre superficies claras (botones amarillos,
  /// snackbars) es [AppPalette.ink] para conservar el contraste.
  static ThemeData dark() {
    final scheme = _darkScheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: AppPalette.textOnDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: _inputDecoration(scheme),
      cardTheme: _cardTheme(
        color: scheme.surfaceContainerHighest,
        border: scheme.outlineVariant,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.textOnDark,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppPalette.textOnDark),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        actionTextColor: AppPalette.goldInk,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── ColorSchemes ─────────────────────────────────────────────────────

  static ColorScheme _lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppPalette.brown,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppPalette.brown,
      onPrimary: AppPalette.white,
      primaryContainer: AppPalette.yellow,
      onPrimaryContainer: AppPalette.ink,
      secondary: AppPalette.goldInk,
      onSecondary: AppPalette.white,
      secondaryContainer: AppPalette.yellow,
      onSecondaryContainer: AppPalette.ink,
      tertiary: AppPalette.yellowDark,
      onTertiary: AppPalette.ink,
      tertiaryContainer: AppPalette.hairline,
      onTertiaryContainer: AppPalette.ink,
      error: AppPalette.statusClosed,
      onError: AppPalette.white,
      surface: AppPalette.white,
      onSurface: AppPalette.ink,
      surfaceDim: AppPalette.hairline,
      surfaceBright: AppPalette.white,
      surfaceContainerLowest: AppPalette.white,
      surfaceContainerLow: AppPalette.white,
      surfaceContainer: AppPalette.white,
      surfaceContainerHigh: AppPalette.white,
      surfaceContainerHighest: AppPalette.white,
      onSurfaceVariant: AppPalette.inkSoft,
      outline: AppPalette.gold,
      outlineVariant: AppPalette.hairline,
      inverseSurface: AppPalette.brown,
      onInverseSurface: AppPalette.white,
      inversePrimary: AppPalette.yellow,
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppPalette.brown,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppPalette.yellow,
      onPrimary: AppPalette.ink,
      primaryContainer: AppPalette.bgDarkHigh,
      onPrimaryContainer: AppPalette.textOnDark,
      secondary: AppPalette.yellowDark,
      onSecondary: AppPalette.ink,
      secondaryContainer: AppPalette.bgDarkHighest,
      onSecondaryContainer: AppPalette.textOnDark,
      tertiary: AppPalette.hairlineStrong,
      onTertiary: AppPalette.ink,
      tertiaryContainer: AppPalette.bgDarkLow,
      onTertiaryContainer: AppPalette.textOnDark,
      error: AppPalette.errorOnBrown,
      onError: AppPalette.ink,
      surface: AppPalette.bgDark,
      onSurface: AppPalette.textOnDark,
      surfaceDim: AppPalette.bgDarkDim,
      surfaceBright: AppPalette.bgDarkHigh,
      surfaceContainerLowest: AppPalette.bgDarkDim,
      surfaceContainerLow: AppPalette.bgDarkLow,
      surfaceContainer: AppPalette.bgDark,
      surfaceContainerHigh: AppPalette.bgDarkHigh,
      surfaceContainerHighest: AppPalette.bgDarkHighest,
      onSurfaceVariant: AppPalette.textOnDark,
      outline: AppPalette.yellowDark,
      outlineVariant: AppPalette.gold,
      inverseSurface: AppPalette.white,
      onInverseSurface: AppPalette.ink,
      inversePrimary: AppPalette.brown,
    );
  }

  // ── Componentes compartidos ──────────────────────────────────────────

  static InputDecorationTheme _inputDecoration(ColorScheme scheme) {
    return InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: _outlineInputBorder(scheme.outline),
      focusedBorder: _outlineInputBorder(scheme.primary, width: 2),
      errorBorder: _outlineInputBorder(scheme.error),
      focusedErrorBorder: _outlineInputBorder(scheme.error, width: 2),
    );
  }

  static OutlineInputBorder _outlineInputBorder(
    Color color, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static CardThemeData _cardTheme({
    required Color color,
    required Color border,
  }) {
    return CardThemeData(
      color: color,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
    );
  }
}
