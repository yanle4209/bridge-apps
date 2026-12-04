import 'package:material_ui/material_ui.dart';

/// Paleta del sistema de diseño de Factura Rápida.
///
/// Tokens extraídos de `DESIGN.md` (Stripe) en
/// `awesome-design-md-main/design-md/stripe/`: índigo para CTA, tinta navy
/// para texto, superficies canvas y bordes hairline. Ruby, magenta, limón y
/// crema son paradas documentadas del gradient mesh (no se usan como
/// colores de botón).
///
/// Los valores marcados como *derivados* no aparecen en el documento: el
/// DESIGN.md solo documenta la pista oscura del dashboard, así que la
/// escalera navy completa, el error legible sobre cada fondo y las hairlines
/// sobre oscuro se han calculado mezclando los tokens documentados y
/// verificando contraste WCAG 2.1.
abstract final class AppPalette {
  // ── 1. Marca — índigo ────────────────────────────────────────────────
  /// Indigo — CTA relleno, énfasis de link, ancla del gradiente.
  static const primary = Color(0xFF533AFD);

  /// Indigo Deep — medios del gradiente y alternativa cálida de presión.
  static const primaryDeep = Color(0xFF4434D4);

  /// Indigo Press — estado presionado del CTA.
  static const primaryPress = Color(0xFF2E2B8C);

  /// Indigo Soft — acentos de producto y texto primario sobre oscuro.
  static const primarySoft = Color(0xFF665EFD);

  /// Indigo Subdued — relleno suave de tags y hover.
  static const primarySubdued = Color(0xFFB9B9F9);

  /// Brand Dark 900 — cromo de superficies oscuras (tarjetas, chrome).
  static const brandDark900 = Color(0xFF1C1E54);

  // ── 2. Tinta ─────────────────────────────────────────────────────────
  /// Ink — texto por defecto; navy profundo, nunca negro puro.
  static const ink = Color(0xFF0D253D);

  /// Ink Secondary — texto secundario sobre claro.
  static const inkSecondary = Color(0xFF273951);

  /// Ink Mute — texto de ayuda, pies de tabla, captions.
  static const inkMute = Color(0xFF64748D);

  /// Ink Mute 2 — equivalente casi idéntico, usado en navegación.
  static const inkMute2 = Color(0xFF61718A);

  /// On Primary — texto sobre indigo o navy oscuro.
  static const onPrimary = Color(0xFFFFFFFF);

  // ── 3. Superficies ───────────────────────────────────────────────────
  /// Canvas — fondo de página por defecto (blanco literal).
  static const canvas = Color(0xFFFFFFFF);

  /// Canvas Soft — off-white frío; fondo del scaffold en tema claro.
  static const canvasSoft = Color(0xFFf6f9fc);

  /// Canvas Cream — crema cálido; interludio del gradiente.
  static const canvasCream = Color(0xFFf5e9d4);

  /// Hairline — bordes de 1px en tarjetas y tablas.
  static const hairline = Color(0xFFe3e8ee);

  /// Hairline Input — hairline más frío para campos de formulario.
  static const hairlineInput = Color(0xFFa8c3de);

  // ── 4. Paradas del gradient mesh ─────────────────────────────────────
  /// Ruby — parada rosa del mesh y highlight; nunca color de botón.
  static const ruby = Color(0xFFea2261);

  /// Magenta — parada rosa más brillante del mesh.
  static const magenta = Color(0xFFf96bee);

  /// Lemon — parada cálida tipo sherbet del mesh.
  static const lemon = Color(0xFF9b6829);

  // ── 5. Estados semánticos ────────────────────────────────────────────
  /// Error — derivado de ruby oscurecido: 6,0:1 sobre blanco.
  static const error = Color(0xFFc0184f);

  /// Error sobre oscuro — derivado de ruby aclarado: 5,8:1 sobre ink.
  static const errorOnDark = Color(0xFFFF6B93);

  /// Error container oscuro — ruby al 18% sobre ink (derivado).
  static const errorContainerDark = Color(0xFF352443);

  /// Éxito — verde legible sobre blanco (token previo, sin cambio).
  static const statusOpen = Color(0xFF15803D);

  /// Advertencia — naranja legible sobre blanco (token previo, sin cambio).
  static const statusBySchedule = Color(0xFFC2410C);

  // ── 6. Escalera navy del tema oscuro (derivada) ──────────────────────
  /// Sombra — `rgba(0,55,112,…)` de los niveles 1 y 2 de elevación.
  static const shadowBlue = Color(0xFF003770);

  /// Hairline sobre oscuro — hairline blanca al 12%.
  static const hairlineDark = Color(0x1FFFFFFF);

  /// Hairline de inputs sobre oscuro — derivado de hairlineInput
  /// oscurecido: 3,9:1 sobre brandDark900.
  static const hairlineInputDark = Color(0xFF7C8CA8);

  /// Navy elevado — brandDark900 aclarado 8% (derivado): diálogos y
  /// superficies flotantes del tema oscuro.
  static const navyElevated = Color(0xFF2E3062);

  // ── 7. Elevación (DESIGN.md → sombras Flutter) ──────────────────────
  /// Nivel 1 — `rgba(0,55,112,0.08) 0 1px 3px` (elevación de tarjeta).
  static const shadowLevel1 = Color(0x14003770);

  /// Nivel 2 — `rgba(0,55,112,0.04) 0 2px 6px` (base del panel flotante).
  static const shadowLevel2 = Color(0x0A003770);
}
