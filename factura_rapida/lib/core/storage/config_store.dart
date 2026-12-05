import 'package:shared_preferences/shared_preferences.dart';

/// Plantillas de diseño para el PDF de la factura.
enum PdfTemplate {
  /// La de siempre: emisor arriba a la izquierda, fecha a la derecha.
  classic,

  /// Cabecera con banda de color y el total destacado.
  modern,

  /// Márgenes estrechos, todo en tablas, la más compacta.
  minimal,
}

extension PdfTemplateX on PdfTemplate {
  String get id => name;

  String label(bool isEs) => switch (this) {
    PdfTemplate.classic => isEs ? 'Clásica' : 'Classic',
    PdfTemplate.modern => isEs ? 'Moderna' : 'Modern',
    PdfTemplate.minimal => isEs ? 'Compacta' : 'Compact',
  };
}

/// Configuración de generación de documentos: link de pago para el QR,
/// plantilla del PDF, recordatorio mensual y parámetros de NCF.
class ConfigStore {
  ConfigStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kPaymentLink = 'cfg_payment_link_v1';
  static const _kTemplate = 'cfg_pdf_template_v1';
  static const _kReminderEnabled = 'cfg_reminder_enabled_v1';
  static const _kReminderDay = 'cfg_reminder_day_v1';
  static const _kNcfEnabled = 'cfg_ncf_enabled_v1';
  static const _kNcfDefault = 'cfg_ncf_default_v1';

  // Link de pago ------------------------------------------------------

  /// Enlace de cobro (Stripe Payment Link, Mercado Pago...). Si tiene
  /// valor, el PDF lo muestra como QR para que el cliente escanee.
  String get paymentLink => _prefs.getString(_kPaymentLink) ?? '';

  Future<void> setPaymentLink(String value) =>
      _prefs.setString(_kPaymentLink, value.trim());

  // Plantilla ---------------------------------------------------------

  PdfTemplate get template {
    final raw = _prefs.getString(_kTemplate);
    return PdfTemplate.values.firstWhere(
      (t) => t.id == raw,
      orElse: () => PdfTemplate.classic,
    );
  }

  Future<void> setTemplate(PdfTemplate value) =>
      _prefs.setString(_kTemplate, value.id);

  // Recordatorio ------------------------------------------------------

  /// Aviso mensual para no dejar de facturar.
  bool get reminderEnabled => _prefs.getBool(_kReminderEnabled) ?? false;

  Future<void> setReminderEnabled(bool value) =>
      _prefs.setBool(_kReminderEnabled, value);

  /// Día del mes (1-28) en que se dispara el aviso. Se limita a 28
  /// para que exista en cualquier mes.
  int get reminderDay => _prefs.getInt(_kReminderDay) ?? 1;

  Future<void> setReminderDay(int value) =>
      _prefs.setInt(_kReminderDay, value.clamp(1, 28));

  // NCF ---------------------------------------------------------------

  bool get ncfEnabled => _prefs.getBool(_kNcfEnabled) ?? false;

  Future<void> setNcfEnabled(bool value) => _prefs.setBool(_kNcfEnabled, value);

  /// Código que se ofrece por defecto al facturar (B01 o B02). La
  /// nota de crédito (B04) no se ofrece aquí: se emite desde el
  /// historial cuando se anula una factura.
  String get ncfDefault => _prefs.getString(_kNcfDefault) ?? 'B02';

  Future<void> setNcfDefault(String value) =>
      _prefs.setString(_kNcfDefault, value == 'B01' ? 'B01' : 'B02');
}
