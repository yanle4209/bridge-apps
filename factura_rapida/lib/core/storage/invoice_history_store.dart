import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/invoice.dart';

/// Historial de facturas emitidas: cada factura se guarda al generar su
/// PDF para poder consultarla o editarla después.
class InvoiceHistoryStore {
  InvoiceHistoryStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'invoice_history_v1';

  /// Historial completo, con la emisión más reciente primero.
  List<Invoice> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((entry) => Invoice.fromJson(entry as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Agrega la factura al historial; si ya existe una con el mismo id
  /// (re-emisión tras editarla) la reemplaza en su lugar en vez de
  /// duplicarla.
  Future<void> save(Invoice invoice) async {
    final list = load();
    final index = list.indexWhere((entry) => entry.id == invoice.id);
    if (index >= 0) {
      list[index] = invoice;
    } else {
      list.insert(0, invoice);
    }
    await _persist(list);
  }

  Future<void> remove(String id) async {
    final list = load()..removeWhere((entry) => entry.id == id);
    await _persist(list);
  }

  Future<void> _persist(List<Invoice> list) {
    final encoded = jsonEncode(
      list.map((invoice) => invoice.toJson()).toList(),
    );
    return _prefs.setString(_key, encoded);
  }
}
