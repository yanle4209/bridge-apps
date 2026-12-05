import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Tipo de comprobante fiscal dominicano (DGII).
///
/// El NCF son 3 caracteres de tipo más una secuencia de 10 dígitos
/// (`B0200000000001`); la secuencia solo avanza, nunca se reutiliza.
enum NcfType {
  /// Crédito fiscal, para compras con RNC.
  b01,

  /// Consumidor final.
  b02,

  /// Nota de crédito, para anular o reducir una factura.
  b04,
}

extension NcfTypeX on NcfType {
  String get code => switch (this) {
    NcfType.b01 => 'B01',
    NcfType.b02 => 'B02',
    NcfType.b04 => 'B04',
  };

  String label(bool isEs) => switch (this) {
    NcfType.b01 => isEs ? 'Crédito fiscal' : 'Tax credit',
    NcfType.b02 => isEs ? 'Consumidor final' : 'Final consumer',
    NcfType.b04 => isEs ? 'Nota de crédito' : 'Credit note',
  };

  static NcfType parse(String? code) => NcfType.values.firstWhere(
    (t) => t.code == code,
    orElse: () => NcfType.b02,
  );
}

/// Secuencias de NCF por tipo, persistidas en el dispositivo.
///
/// Mismo criterio que la numeración de facturas: el contador solo
/// avanza, así que anular una factura no devuelve su número.
class NcfStore {
  NcfStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'ncf_sequences_v1';

  Map<String, int> _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> _save(Map<String, int> all) =>
      _prefs.setString(_key, jsonEncode(all));

  /// Último folio asignado de [type] (0 si aún no se emitió ninguno).
  int lastAssigned(NcfType type) => _load()[type.code] ?? 0;

  /// Folio que llevará el próximo comprobante de [type].
  int next(NcfType type) => lastAssigned(type) + 1;

  /// Reserva el folio siguiente y devuelve el NCF completo de 13
  /// caracteres (`B0200000000001`).
  Future<String> reserve(NcfType type) async {
    final value = lastAssigned(type) + 1;
    final all = _load()..[type.code] = value;
    await _save(all);
    return format(type, value);
  }

  /// Formatea un NCF: tipo más secuencia de 10 dígitos con ceros,
  /// 13 caracteres en total, como exige la DGII.
  static String format(NcfType type, int sequence) =>
      '${type.code}${sequence.toString().padLeft(10, '0')}';
}
