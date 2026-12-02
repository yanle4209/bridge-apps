import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/invoice.dart';

/// Guarda el borrador de la factura en curso para no perderlo al cerrar la app.
class InvoiceStore {
  InvoiceStore(this._prefs);

  final SharedPreferences _prefs;

  static const _keyDraft = 'invoice_draft_v1';

  Invoice? load() {
    final raw = _prefs.getString(_keyDraft);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Invoice.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Invoice invoice) {
    return _prefs.setString(_keyDraft, jsonEncode(invoice.toJson()));
  }

  Future<void> clear() => _prefs.remove(_keyDraft);
}
