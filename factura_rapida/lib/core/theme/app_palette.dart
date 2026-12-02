import 'package:material_ui/material_ui.dart';

/// Paleta de colores de la marca, extraída de `PALETA_COLORES.txt`
/// (raíz del workspace).
///
/// Los colores marcados como *derivados* no aparecen en el documento: son
/// necesarios para el tema oscuro, donde hace falta un marrón más claro que el
/// fondo para las tarjetas y un rojo legible sobre marrón. Se han calculado
/// aclarando/oscureciendo los colores de la paleta manteniendo el matiz.
abstract final class AppPalette {
  // ── 1. Marca ──────────────────────────────────────────────────────────
  /// Amarillo BuscandoAndo — rellenos, acentos y el "Ando" del logotipo.
  static const yellow = Color(0xFFFBBF24);

  /// Amarillo claro — hover suave.
  static const yellowLight = Color(0xFFFCD34D);

  /// Amarillo oscuro — versión oscura del amarillo.
  static const yellowDark = Color(0xFFD99A0B);

  /// Marrón — superficies, bordes y el "Buscando" del logotipo.
  /// Es el primario del tema claro.
  static const brown = Color(0xFF513E0C);

  /// Dorado títulos — títulos grandes.
  static const gold = Color(0xFFA67E18);

  /// Dorado texto — enlaces y texto dorado legible (4,9:1).
  static const goldInk = Color(0xFF8F6C14);

  /// Gris olivo — metadatos e iconos.
  static const greyOlive = Color(0xFF66615A);

  /// Negro marca — marca oscura puntual.
  static const brandBlack = Color(0xFF000600);

  // ── 2. Lienzo (blanco literal) ────────────────────────────────────────
  /// Fondo, superficie y tarjetas.
  static const white = Color(0xFFFFFFFF);

  /// Filete — bordes finos de tarjetas y separadores.
  static const hairline = Color(0xFFE2E1C9);

  /// Filete fuerte — bordes de destacados y hover.
  static const hairlineStrong = Color(0xFFD4D3B6);

  // ── 3. Texto ──────────────────────────────────────────────────────────
  /// Tinta principal — texto normal.
  static const ink = Color(0xFF1F1A1A);

  /// Texto suave — texto secundario.
  static const inkSoft = Color(0xFF5B564D);

  /// Gris texto — todos los textos del tema oscuro (5,0:1 sobre la
  /// superficie más clara). No sirve sobre amarillo o blanco: ahí el
  /// texto es [ink].
  static const textOnDark = Color(0xFFA6A5A4);

  // ── 4. Estados operativos ─────────────────────────────────────────────
  static const statusOpen = Color(0xFF15803D);
  static const statusClosed = Color(0xFFDC2626);
  static const statusBySchedule = Color(0xFFC2410C);

  // ── Derivados para el tema oscuro ─────────────────────────────────────
  /// Fondo del tema oscuro (`#291E01`).
  static const bgDark = Color(0xFF291E01);

  /// Por debajo del fondo: superficie "apagada" y contenedores de menor
  /// elevación.
  static const bgDarkDim = Color(0xFF1D1401);

  /// Un paso por debajo del fondo.
  static const bgDarkLow = Color(0xFF221801);

  /// Un paso por encima del fondo (contenedores de mayor elevación).
  static const bgDarkHigh = Color(0xFF2B2110);

  /// Fondo de los widgets — tarjetas, campos y menús sobre [bgDark].
  static const bgDarkHighest = Color(0xFF2E2613);

  /// Rojo legible sobre el marrón: `statusClosed` solo llega a 2,13:1.
  static const errorOnBrown = Color(0xFFFF8A80);
}
