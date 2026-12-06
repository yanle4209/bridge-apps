import 'package:shared_preferences/shared_preferences.dart';

import '../license/license.dart';

/// Estado de la licencia Pro en el dispositivo.
///
/// Guarda el código activado y lo revalida en cada lectura: si la regla
/// de firma cambia en una actualización, los códigos que ya no cumplen
/// desactivan las funciones Pro automáticamente.
class ProStore {
  ProStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'pro_license_v1';

  /// Código actualmente activado, o `null` si la app es la versión gratis.
  String? get licenseCode => _prefs.getString(_key);

  bool get isPro => switch (verifyLicense(licenseCode ?? '')) {
    LicenseStatus.valid => true,
    _ => false,
  };

  /// Activa Pro con el código escrito por el usuario. Devuelve el
  /// resultado para que la UI distinga un código mal escrito de uno
  /// inventado.
  Future<LicenseStatus> activate(String input) async {
    final status = verifyLicense(input);
    if (!status.isValid) return status;
    await _prefs.setString(_key, _format(input));
    return status;
  }

  /// Deja el código como quedó escrito (con guiones) para mostrarlo en
  /// Ajustes.
  static String _format(String input) {
    final raw = input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final blocks = <String>[];
    for (var i = 0; i < raw.length; i += 6) {
      blocks.add(raw.substring(i, i + 6));
    }
    return blocks.join('-');
  }
}
