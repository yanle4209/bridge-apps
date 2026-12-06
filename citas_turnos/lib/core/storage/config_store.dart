import 'package:shared_preferences/shared_preferences.dart';

/// Configuración de la app: recordatorio previo a cada cita y datos
/// del negocio que encabezan el PDF de confirmación.
class ConfigStore {
  ConfigStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kReminderEnabled = 'cfg_reminder_enabled_v1';
  static const _kReminderMinutes = 'cfg_reminder_minutes_v1';
  static const _kBusinessName = 'cfg_business_name_v1';
  static const _kBusinessPhone = 'cfg_business_phone_v1';

  // Recordatorio de citas ---------------------------------------------

  /// Aviso local antes de que empiece cada cita (función gratis).
  bool get reminderEnabled => _prefs.getBool(_kReminderEnabled) ?? true;

  Future<void> setReminderEnabled(bool value) =>
      _prefs.setBool(_kReminderEnabled, value);

  /// Minutos de antelación del aviso. Se limitan a un rango razonable
  /// para que la notificación nunca quede programada en el pasado por
  /// un valor descabellado.
  int get reminderMinutes => _prefs.getInt(_kReminderMinutes) ?? 30;

  Future<void> setReminderMinutes(int value) =>
      _prefs.setInt(_kReminderMinutes, value.clamp(5, 10080));

  // Datos del negocio --------------------------------------------------

  /// Nombre del negocio/profesional: encabeza el PDF y firma el
  /// mensaje de WhatsApp.
  String get businessName => _prefs.getString(_kBusinessName) ?? '';

  Future<void> setBusinessName(String value) =>
      _prefs.setString(_kBusinessName, value.trim());

  /// Teléfono de contacto que aparece en el PDF de confirmación.
  String get businessPhone => _prefs.getString(_kBusinessPhone) ?? '';

  Future<void> setBusinessPhone(String value) =>
      _prefs.setString(_kBusinessPhone, value.trim());
}
