import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _keyLocale = 'locale';
  static const _keyTheme = 'themeMode';

  String get appName => 'Factura Rápida';

  ThemeMode get themeMode {
    final v = _prefs.getString(_keyTheme);
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Locale get locale {
    final v = _prefs.getString(_keyLocale);
    if (v == 'en') return const Locale('en');
    return const Locale('es');
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_keyLocale, locale.languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final v = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    };
    await _prefs.setString(_keyTheme, v);
    notifyListeners();
  }

  /// Vuelve a leer las preferencias y avisa a la UI. Se usa tras
  /// restaurar un respaldo, cuando los valores cambiaron por fuera.
  void reload() => notifyListeners();
}
