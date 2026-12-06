import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Temas claro y oscuro de Factura Rápida, sobre la paleta BuscandoAndo
/// (`PALETA_COLORES.txt`), con la geometría del sistema Stripe
/// (`DESIGN.md` en `awesome-design-md-main/design-md/stripe/`).
///
/// Principios aplicados:
///  * CTA relleno en amarillo `#FBBF24` con tinta `#1F1A1A` encima y
///    geometría pill (9999px); presión al amarillo oscuro `#D99A0B`.
///  * El rol `primary` del scheme se resuelve en dorado `#8F6C14`
///    (4,9:1) en claro y en amarillo `#E9AE12` (9,6:1) en oscuro, para
///    que texto, iconos, contorno, foco y radio sean siempre legibles:
///    el amarillo `#FBBF24` no llega a 3:1 sobre blanco.
///  * Superficies blancas con filete `#C7C6B0`; inputs con radio 6px,
///    filete `#8F8D80` (3,3:1) y foco en dorado.
///  * Tipografía peso 300 con tracking negativo en display y títulos;
///    botones en peso 400; `tnum` en celdas de dinero (inputs y `_Totals`).
///  * Sombras: nivel 1 `rgba(31,26,26,0.05) 0 1px 2px` en tarjetas; la
///    pista oscura usa la escalera neutra documentada en [AppPalette].
///
/// Contraste verificado (WCAG 2.1):
///  * texto normal ≥ 4,5:1 — ink/canvas-soft ~17; tinta sobre amarillo
///    10,3; dorado/blanco 4,9; ink-mute/blanco 6,1; error/blanco 4,8;
///    dark-ink/dark-canvas 15,4; dark-ink-mute/dark-surface 7,2.
///  * foco y controles ≥ 3:1 — dorado/blanco 4,9; filete de control
///    claro 3,3 y oscuro 3,4. El filete de tarjeta es decorativo.
class AppTheme {
  AppTheme._();

  /// Tema claro: scaffold en canvas-soft `#FBFBFA`, tarjetas y inputs en
  /// blanco con filete, CTA amarillo pill.
  static ThemeData light() => _theme(_lightScheme());

  /// Tema oscuro: shell `#0F0F0F`, tarjetas `#171717` y acento amarillo
  /// `#E9AE12` con tinta encima.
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
        // es blanco sobre canvas-soft. El foco usa scheme.primary (dorado
        // en claro, amarillo en oscuro): siempre ≥4,9:1 sobre su fondo.
        fill: isDark ? scheme.surface : scheme.surfaceContainerHighest,
        border: scheme.outline,
        focus: scheme.primary,
        error: scheme.error,
      ),
      cardTheme: _cardTheme(
        color: scheme.surfaceContainerHigh,
        border: scheme.outlineVariant,
        // Nivel 1 solo sobre claro: en la pista oscura la sombra no se
        // percibe.
        elevation: isDark ? 0 : 1,
        shadowColor: isDark ? null : AppPalette.shadowLevel1,
      ),
      dividerTheme: DividerThemeData(color: AppPalette.hairline),
      filledButtonTheme: FilledButtonThemeData(
        style: _pill(
          // Relleno amarillo con tinta encima (la paleta exige tinta
          // oscura sobre amarillo); funciona igual en ambos temas.
          background: AppPalette.primary,
          foreground: AppPalette.ink,
          pressed: AppPalette.primaryPress,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        // scheme.primary: dorado legible en claro, ámbar en oscuro.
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
        // Ámbar pálido: legible sobre marrón (claro) y sobre #222.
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
      // En claro el amarillo no sirve como texto o contorno (1,7:1 sobre
      // blanco): el rol primary se resuelve en dorado legible (4,9:1) y
      // el relleno amarillo vive explícito en el CTA (AppPalette.primary).
      primary: AppPalette.goldInk,
      onPrimary: AppPalette.canvas,
      primaryContainer: AppPalette.primarySubdued,
      onPrimaryContainer: AppPalette.primaryDeep,
      secondary: AppPalette.primaryDeep,
      onSecondary: AppPalette.canvas,
      secondaryContainer: AppPalette.primarySubdued,
      onSecondaryContainer: AppPalette.primaryDeep,
      tertiary: AppPalette.primaryPress,
      onTertiary: AppPalette.ink,
      tertiaryContainer: AppPalette.canvasCream,
      onTertiaryContainer: AppPalette.ink,
      error: AppPalette.error,
      onError: AppPalette.canvas,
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
      outlineVariant: AppPalette.hairlineStrong,
      inverseSurface: AppPalette.primaryDeep,
      onInverseSurface: AppPalette.canvas,
      inversePrimary: AppPalette.primarySubdued,
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppPalette.primarySoft,
      brightness: Brightness.dark,
    ).copyWith(
      // Sobre la escalera oscura el amarillo #E9AE12 mantiene 9,6:1 como
      // texto y contorno, y el CTA (relleno #FBBF24) lleva tinta encima.
      primary: AppPalette.primarySoft,
      onPrimary: AppPalette.ink,
      primaryContainer: AppPalette.primaryDeep,
      onPrimaryContainer: AppPalette.canvas,
      secondary: AppPalette.primarySoft,
      onSecondary: AppPalette.ink,
      secondaryContainer: AppPalette.primaryDeep,
      onSecondaryContainer: AppPalette.canvas,
      tertiary: AppPalette.primarySoft,
      onTertiary: AppPalette.ink,
      tertiaryContainer: AppPalette.darkSurfaceHigh,
      onTertiaryContainer: AppPalette.darkInk,
      error: AppPalette.errorOnDark,
      onError: AppPalette.ink,
      errorContainer: AppPalette.errorContainerDark,
      onErrorContainer: AppPalette.errorOnDark,
      surface: AppPalette.darkCanvas,
      onSurface: AppPalette.darkInk,
      surfaceDim: AppPalette.darkCanvas,
      surfaceBright: AppPalette.darkSurfaceHigh,
      surfaceContainerLowest: AppPalette.darkCanvas,
      surfaceContainerLow: AppPalette.darkCanvas,
      surfaceContainer: AppPalette.darkSurface,
      surfaceContainerHigh: AppPalette.darkSurface,
      surfaceContainerHighest: AppPalette.darkSurfaceHigh,
      onSurfaceVariant: AppPalette.darkInkMute,
      outline: AppPalette.hairlineInputDark,
      outlineVariant: AppPalette.hairlineDark,
      inverseSurface: AppPalette.darkSurfaceHigh,
      onInverseSurface: AppPalette.darkInk,
      inversePrimary: AppPalette.primarySoft,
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

  /// Input: radio 6px, 1px filete de control, foco en el primario del
  /// scheme y `tnum` en todo texto de campo (celdas numéricas del
  /// documento).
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
