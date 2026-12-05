import 'package:shared_preferences/shared_preferences.dart';

/// Numeración correlativa de facturas (función Pro).
///
/// El folio se asigna al emitir y nunca se reutiliza: el contador solo
/// avanza, así que editar o borrar una factura del historial no vuelve a
/// usar su número y la serie queda sin huecos.
class InvoiceNumberStore {
  InvoiceNumberStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'invoice_number_v1';

  /// Último folio asignado (0 si aún no se emitió ninguna).
  int get lastAssigned => _prefs.getInt(_key) ?? 0;

  /// Folio que llevará la próxima factura emitida.
  int get next => lastAssigned + 1;

  /// Reserva el folio siguiente y devuelve su valor con ceros a la
  /// izquierda (`00042`), el formato habitual en facturas.
  Future<String> reserve() async {
    final value = lastAssigned + 1;
    await _prefs.setInt(_key, value);
    return format(value);
  }

  /// Formatea un folio como cinco dígitos (`42` → `00042`).
  static String format(int value) => value.toString().padLeft(5, '0');
}
