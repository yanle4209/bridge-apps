import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/client.dart';

/// Directorio de clientes guardados (nombre, RNC, teléfono y productos
/// habituales). Mismo esquema que el historial: JSON en preferencias,
/// sin backend.
class ClientStore {
  ClientStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'clients_v1';

  /// Todos los clientes, ordenados por nombre.
  List<Client> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final clients =
          list
              .map((entry) => Client.fromJson(entry as Map<String, dynamic>))
              .toList()
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );
      return clients;
    } catch (_) {
      return [];
    }
  }

  /// Busca por nombre o RNC, para el buscador del directorio.
  List<Client> search(String query) {
    final all = load();
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return all;
    return all
        .where(
          (client) =>
              client.name.toLowerCase().contains(needle) ||
              client.taxId.toLowerCase().contains(needle),
        )
        .toList();
  }

  /// Guarda el cliente; si ya existe uno con su id lo reemplaza.
  Future<void> save(Client client) async {
    final list = load();
    final index = list.indexWhere((entry) => entry.id == client.id);
    if (index >= 0) {
      list[index] = client;
    } else {
      list.add(client);
    }
    await _persist(list);
  }

  Future<void> remove(String id) async {
    final list = load()..removeWhere((entry) => entry.id == id);
    await _persist(list);
  }

  Future<void> _persist(List<Client> list) {
    final encoded = jsonEncode(list.map((client) => client.toJson()).toList());
    return _prefs.setString(_key, encoded);
  }
}
