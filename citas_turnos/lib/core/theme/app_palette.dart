import 'package:material_ui/material_ui.dart';

/// Paleta BuscandoAndo — identidad de marca de Citas y turnos (y de todas
/// las apps del workspace). Tokens tomados de `PALETA_COLORES.txt`:
///
///  * Marca: amarillo `#FBBF24` en rellenos (CTA, sello Pro) con tinta
///    `#1F1A1A` encima; dorados `#A67E18`/`#8F6C14` para acentos y texto
///    dorado legible; marrón `#513E0C` como superficie oscura de marca.
///  * Neutros: tinta `#1F1A1A`, canvas blanco literal `#FFFFFF`, filetes
///    cálidos `#E2E1C9`/`#C7C6B0` y estados `#15803D`/`#DC2626`/`#C2410C`.
///  * Modo oscuro: escalera `#0F0F0F`/`#171717`/`#222222`, texto
///    `#E8E7D5`/`#A6A598` y amarillo `#E9AE12` como acento.
///
/// Nota sobre el amarillo: `#FBBF24` no llega a 3:1 sobre blanco, así que
/// el rol `primary` del `ColorScheme` se resuelve en dorado legible
/// (`goldInk`, 4,9:1) para texto, iconos, contorno y foco; el relleno
/// amarillo se aplica explícito en el CTA. Contrastes verificados WCAG 2.1.
abstract final class AppPalette {
  // ── 1. Marca ─────────────────────────────────────────────────────────
  /// Amarillo BuscandoAndo — CTA relleno, sello de marca y acentos
  /// (10,3:1 con tinta `#1F1A1A`).
  static const primary = Color(0xFFFBBF24);

  /// Amarillo oscuro — presión del CTA y acento terciario (7:1 con tinta).
  static const primaryPress = Color(0xFFD99A0B);

  /// Marrón — tinta sobre amarillo suave y superficie oscura de marca
  /// (snackbar, bandas del PDF): 10,3:1 sobre blanco, 9,2:1 sobre
  /// `primarySubdued`.
  static const primaryDeep = Color(0xFF513E0C);

  /// Amarillo modo oscuro — acento, texto y contorno sobre fondo oscuro
  /// (9,6:1 sobre `darkCanvas`).
  static const primarySoft = Color(0xFFE9AE12);

  /// Amarillo suave (20% sobre blanco, derivado) — relleno de tags y
  /// contenedores primarios.
  static const primarySubdued = Color(0xFFFEF2D3);

  /// Dorado texto — rol `primary` en tema claro: enlaces, iconos y texto
  /// dorado legible (4,9:1 sobre blanco).
  static const goldInk = Color(0xFF8F6C14);

  /// Dorado títulos — acentos y parada cálida del gradiente (3,7:1 sobre
  /// blanco; solo texto grande o gráfico).
  static const brandGold = Color(0xFFA67E18);

  // ── 2. Tinta ─────────────────────────────────────────────────────────
  /// Tinta principal — texto normal y texto sobre amarillo (TextOnYellow);
  /// nunca negro puro.
  static const ink = Color(0xFF1F1A1A);

  /// Texto suave — texto secundario (7,3:1 sobre blanco).
  static const inkSecondary = Color(0xFF5B564D);

  /// Metadatos — texto apagado, captions y estados sin mostrar (6,1:1
  /// sobre blanco).
  static const inkMute = Color(0xFF66615A);

  // ── 3. Superficies ───────────────────────────────────────────────────
  /// Blanco literal — fondo, tarjetas y inputs (regla 1 de la paleta).
  static const canvas = Color(0xFFFFFFFF);

  /// Off-white cálido — scaffold del tema claro.
  static const canvasSoft = Color(0xFFFBFBFA);

  /// Crema (amarillo al 15%, derivado) — interludio del gradiente y
  /// contenedor terciario.
  static const canvasCream = Color(0xFFFEF5DE);

  /// Filete — divisores y separadores finos (decorativo).
  static const hairline = Color(0xFFE2E1C9);

  /// Filete fuerte — bordes de tarjetas, diálogos y chip sin seleccionar.
  static const hairlineStrong = Color(0xFFC7C6B0);

  /// Filete de control — borde de input sin foco (3,3:1 sobre blanco).
  static const hairlineInput = Color(0xFF8F8D80);

  // ── 4. Estados semánticos ────────────────────────────────────────────
  /// Error — rojo legible sobre blanco (4,8:1).
  static const error = Color(0xFFDC2626);

  /// Error sobre oscuro — derivado de error aclarado (6,9:1 sobre
  /// `darkCanvas`).
  static const errorOnDark = Color(0xFFF87171);

  /// Error container oscuro — error al 18% sobre `darkCanvas` (derivado).
  static const errorContainerDark = Color(0xFF341313);

  /// Abierto / cita completada — verde legible sobre blanco (4,9:1).
  static const statusOpen = Color(0xFF15803D);

  /// Por horario / cita pendiente — naranja legible sobre blanco (4,8:1).
  static const statusBySchedule = Color(0xFFC2410C);

  // ── 5. Escalera del tema oscuro ──────────────────────────────────────
  /// Fondo — scaffold del tema oscuro.
  static const darkCanvas = Color(0xFF0F0F0F);

  /// Superficie — tarjetas y chrome del tema oscuro.
  static const darkSurface = Color(0xFF171717);

  /// Superficie elevada — diálogos, snackbar y superficies flotantes.
  static const darkSurfaceHigh = Color(0xFF222222);

  /// Texto principal sobre oscuro (15,4:1 sobre `darkCanvas`).
  static const darkInk = Color(0xFFE8E7D5);

  /// Texto secundario sobre oscuro (7,2:1 sobre `darkSurface`).
  static const darkInkMute = Color(0xFFA6A598);

  /// Filete sobre oscuro — divisor decorativo (derivado).
  static const hairlineDark = Color(0xFF2E2D2B);

  /// Filete de control sobre oscuro (3,4:1 sobre `darkCanvas`).
  static const hairlineInputDark = Color(0xFF6A685F);

  // ── 6. Elevación (paleta → sombras Flutter) ──────────────────────────
  /// Nivel 1 — `rgba(31,26,26,0.05) 0 1px 2px` (elevación de tarjeta).
  static const shadowLevel1 = Color(0x0D1F1A1A);

  /// Nivel 2 — `rgba(31,26,26,0.06) 0 10px 26px` (panel flotante).
  static const shadowLevel2 = Color(0x0F1F1A1A);
}
