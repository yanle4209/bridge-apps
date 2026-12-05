import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'logo_store.dart';

/// Exporta y restaura todos los datos de la app en un archivo JSON.
///
/// Todo vive en preferencias locales, así que volcar esa lista es un
/// respaldo completo: clientes, historial, licencia Pro, numeración y
/// ajustes. El logo viaja en base64 porque se guarda como archivo.
class BackupStore {
  BackupStore(this._prefs, {this.logo});

  final SharedPreferences _prefs;
  final LogoStore? logo;

  static const format = 'factura_rapida-backup';
  static const version = 1;

  /// JSON listo para escribir en un archivo y compartir.
  Future<String> exportJson() async {
    final data = <String, dynamic>{};
    for (final key in _prefs.getKeys().toList()..sort()) {
      final value = _prefs.get(key);
      if (_isSupported(value)) data[key] = value;
    }

    final payload = <String, dynamic>{
      'format': format,
      'version': version,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': data,
    };

    // El logo no está en preferencias: se añade aparte.
    final logoBytes = await logo?.load();
    if (logoBytes != null) payload['logo'] = base64Encode(logoBytes);

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static bool _isSupported(Object? value) =>
      value is String ||
      value is int ||
      value is double ||
      value is bool ||
      value is List<String>;

  /// Restaura un respaldo, reemplazando todo lo guardado.
  /// Devuelve `false` si el archivo no es un respaldo de esta app.
  Future<bool> importJson(String raw) async {
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return false;
    }
    if (decoded is! Map<String, dynamic>) return false;
    if (decoded['format'] != format) return false;
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) return false;

    // Se limpia todo antes de escribir: el resultado debe ser idéntico
    // al del dispositivo de origen, sin claves sueltas de antes.
    await _prefs.clear();
    for (final entry in data.entries) {
      await _write(entry.key, entry.value);
    }

    final logoData = decoded['logo'];
    if (logo != null) {
      if (logoData is String && logoData.isNotEmpty) {
        await logo!.save(base64Decode(logoData));
      } else {
        await logo!.clear();
      }
    }
    return true;
  }

  Future<void> _write(String key, Object? value) async {
    if (value is String) {
      await _prefs.setString(key, value);
    } else if (value is bool) {
      await _prefs.setBool(key, value);
    } else if (value is int) {
      await _prefs.setInt(key, value);
    } else if (value is double) {
      await _prefs.setDouble(key, value);
    } else if (value is List) {
      await _prefs.setStringList(key, value.cast<String>());
    }
  }
}
