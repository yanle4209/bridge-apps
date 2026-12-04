import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Temas claro y oscuro de Factura Rápida, construidos sobre el sistema de
/// diseño de Stripe (`DESIGN.md` en
/// `awesome-design-md-main/design-md/stripe/`).
///
/// Principios aplicados:
///  * CTA único en índigo `#533afd` con geometría pill (9999px) y presión
///    a `#2e2b8c` (`primary-press`).
///  * Superficies canvas con bordes hairline `#e3e8ee`; inputs con radio
///    6px y hairline-input `#a8c3de`; foco en índigo.
///  * Tipografía peso 300 con tracking negativo en display y títulos;
///    botones en peso 400; `tnum` en celdas de dinero (inputs y `_Totals`).
///  * Sombras: nivel 1 `rgba(0,55,112,0.08) 0 1px 3px` en tarjetas; la
///    pista oscura usa la escalera navy derivada en [AppPalette].
///
/// Contraste verificado (WCAG 2.1):
///  * texto normal ≥ 4,5:1 — ink/canvas-soft ~15; blanco/índigo 6,1;
///    ink-mute/blanco 4,75; error/blanco 6,0; subdued/navy 8,5;
///    error-on-dark/navy 5,8.
///  * foco y controles ≥ 3:1 — índigo/blanco 6,1; hairline-input oscuro
///    3,9 sobre brand-dark-900. El hairline claro es un filete decorativo
///    de tarjeta, no el límite de un control esencial.
class AppTheme {
  AppTheme._();

  /// Tema claro: scaffold en canvas-soft `#f6f9fc`, tarjetas y inputs en
  /// blanco con filete, CTA índigo pill.
  static ThemeData light() => _theme(_lightScheme());

  /// Tema oscuro: shell navy (ink `#0d253d`), tarjetas brand-dark-900 y
  /// primario índigo suave para legibilidad sobre oscuro.
  static ThemeData dark() => _theme(_darkScheme());

  static ThemeData _theme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _textTheme().apply(
        displayColor: scheme.onSurface,
        bodyColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surfaceContainer,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: _inputDecoration(
        // En oscuro el input se hunde (más oscuro que la tarjeta); en claro
        // es blanco sobre canvas-soft.
        fill: isDark ? scheme.surface : scheme.surfaceContainerHighest,
        border: scheme.outline,
        focus: scheme.primary,
        error: scheme.error,
      ),
      cardTheme: _cardTheme(
        color: scheme.surfaceContainerHigh,
        border: scheme.outlineVariant,
        // Nivel 1 solo sobre claro: en navy la sombra no se percibe.
        elevation: isDark ? 0 : 1,
        shadowColor: isDark ? null : AppPalette.shadowLevel1,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      filledButtonTheme: FilledButtonThemeData(
        style: _pill(
          background: scheme.primary,
          foreground: scheme.onPrimary,
          // primary-press en claro; en oscuro el CTA (soft) se oscurece al
          // índigo base.
          pressed: isDark ? AppPalette.primary : AppPalette.primaryPress,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _pill(foreground: scheme.primary, side: scheme.primary),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _pill(foreground: scheme.primary),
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
        actionTextColor: AppPalette.primarySubdued,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── ColorSchemes ─────────────────────────────────────────────────────

  static ColorScheme _lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppPalette.primary,
      onPrimary: AppPalette.onPrimary,
      primaryContainer: AppPalette.primarySubdued,
      onPrimaryContainer: AppPalette.primaryPress,
      secondary: AppPalette.primaryDeep,
      onSecondary: AppPalette.onPrimary,
      secondaryContainer: AppPalette.primarySubdued,
      onSecondaryContainer: AppPalette.primaryPress,
      tertiary: AppPalette.lemon,
      onTertiary: AppPalette.onPrimary,
      tertiaryContainer: AppPalette.canvasCream,
      onTertiaryContainer: AppPalette.ink,
      error: AppPalette.error,
      onError: AppPalette.onPrimary,
      surface: AppPalette.canvasSoft,
      onSurface: AppPalette.ink,
      surfaceDim: AppPalette.hairline,
      surfaceBright: AppPalette.canvas,
      surfaceContainerLowest: AppPalette.canvas,
      surfaceContainerLow: AppPalette.canvasSoft,
      surfaceContainer: AppPalette.canvasSoft,
      surfaceContainerHigh: AppPalette.canvas,
      surfaceContainerHighest: AppPalette.canvas,
      onSurfaceVariant: AppPalette.inkSecondary,
      outline: AppPalette.hairlineInput,
      outlineVariant: AppPalette.hairline,
      inverseSurface: AppPalette.brandDark900,
      onInverseSurface: AppPalette.canvas,
      inversePrimary: AppPalette.primarySubdued,
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.dark,
    ).copyWith(
      // Sobre navy el índigo suave mantiene ≥3:1 como texto y contorno;
      // el base #533afd solo llegaría a 2,5:1.
      primary: AppPalette.primarySoft,
      onPrimary: AppPalette.onPrimary,
      primaryContainer: AppPalette.primaryDeep,
      onPrimaryContainer: AppPalette.onPrimary,
      secondary: AppPalette.primarySubdued,
      onSecondary: AppPalette.primaryPress,
      secondaryContainer: AppPalette.primaryDeep,
      onSecondaryContainer: AppPalette.onPrimary,
      tertiary: AppPalette.canvasCream,
      onTertiary: AppPalette.ink,
      tertiaryContainer: AppPalette.brandDark900,
      onTertiaryContainer: AppPalette.canvasCream,
      error: AppPalette.errorOnDark,
      onError: AppPalette.ink,
      errorContainer: AppPalette.errorContainerDark,
      onErrorContainer: AppPalette.errorOnDark,
      surface: AppPalette.ink,
      onSurface: AppPalette.canvas,
      surfaceDim: AppPalette.ink,
      surfaceBright: AppPalette.navyElevated,
      surfaceContainerLowest: AppPalette.ink,
      surfaceContainerLow: AppPalette.ink,
      surfaceContainer: AppPalette.brandDark900,
      surfaceContainerHigh: AppPalette.brandDark900,
      surfaceContainerHighest: AppPalette.navyElevated,
      onSurfaceVariant: AppPalette.primarySubdued,
      outline: AppPalette.hairlineInputDark,
      outlineVariant: AppPalette.hairlineDark,
      inverseSurface: AppPalette.navyElevated,
      onInverseSurface: AppPalette.canvas,
      inversePrimary: AppPalette.primaryDeep,
    );
  }

  // ── Tipografía (DESIGN.md → jerarquía Stripe) ───────────────────────

  /// Jerarquía tipográfica: display/títulos en peso 300 con tracking
  /// negativo (la firma editorial de Stripe), cuerpo en 300, captions y
  /// botones en 400, micro en 300. Tamaños alineados a M3 con las
  /// medidas del documento (display-xxl 56/300/-1.4 … micro 11/300).
  static TextTheme _textTheme() {
    return const TextTheme(
      displayLarge: TextStyle(
        fontSize: 56,
        fontWeight: FontWeight.w300,
        letterSpacing: -1.4,
        height: 1.03,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.96,
        height: 1.15,
      ),
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.72,
        height: 1.1,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.64,
        height: 1.1,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.3,
        height: 1.12,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.24,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.22,
        height: 1.2,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.16,
        height: 1.4,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w300,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w300,
        height: 1.4,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w300,
        height: 1.4,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.3,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.0,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.2,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w300,
        height: 1.2,
      ),
    );
  }

  // ── Componentes compartidos ──────────────────────────────────────────

  /// Botón pill: `rounded.pill` 9999px, padding 16×12 (≥40dp de alto, sin
  /// bajar del mínimo documentado 8×16), label 16/400 y presión al token
  /// `primary-press` cuando se pasa [pressed].
  static ButtonStyle _pill({
    Color? background,
    required Color foreground,
    Color? side,
    Color? pressed,
  }) {
    return ButtonStyle(
      backgroundColor: background == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) =>
                  pressed != null && states.contains(WidgetState.pressed)
                  ? pressed
                  : background,
            ),
      foregroundColor: WidgetStatePropertyAll(foreground),
      side: side == null
          ? null
          : WidgetStatePropertyAll(BorderSide(color: side)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.0),
      ),
      elevation: const WidgetStatePropertyAll(0),
    );
  }

  /// Input: radio 6px, 1px hairline-input, foco índigo y `tnum` en todo
  /// texto de campo (celdas numéricas del documento).
  static InputDecorationTheme _inputDecoration({
    required Color fill,
    required Color border,
    required Color focus,
    required Color error,
  }) {
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      // 8×12 del documento + 9 vertical para respetar el mínimo táctil
      // de 40dp con el cuerpo a 16px.
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      border: _outlineInputBorder(border),
      focusedBorder: _outlineInputBorder(focus, width: 1.5),
      errorBorder: _outlineInputBorder(error),
      focusedErrorBorder: _outlineInputBorder(error, width: 1.5),
    );
  }

  static OutlineInputBorder _outlineInputBorder(
    Color color, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  /// Tarjeta: radio 12px (`rounded.lg`) con filete 1px; nivel 1 de
  /// elevación sobre claro.
  static CardThemeData _cardTheme({
    required Color color,
    required Color border,
    required double elevation,
    Color? shadowColor,
  }) {
    return CardThemeData(
      color: color,
      elevation: elevation,
      shadowColor: shadowColor,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
    );
  }
}
