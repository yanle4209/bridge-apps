import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/appointment.dart';
import '../../models/client.dart';

/// Directorio de clientes guardados (nombre, teléfono y servicio
/// habitual). Mismo esquema que la agenda: JSON en preferencias.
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
            ..sort((a, b) => _fold(a.name).compareTo(_fold(b.name)));
      return clients;
    } catch (_) {
      return [];
    }
  }

  /// Busca por nombre o teléfono, para el buscador del directorio.
  /// El texto se compara sin acentos ni mayúsculas y el teléfono solo
  /// con dígitos, para que `829-555-0100` se encuentre tecleando
  /// `8295550100` y "perez" encuentre a "Pérez".
  List<Client> search(String query) {
    final all = load();
    final needle = _fold(query.trim());
    if (needle.isEmpty) return all;
    final digits = needle.replaceAll(RegExp(r'\D'), '');
    return all
        .where(
          (client) =>
              _fold(client.name).contains(needle) ||
              (digits.isNotEmpty &&
                  client.phone.replaceAll(RegExp(r'\D'), '').contains(digits)),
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

  /// Enlaza una cita con su cliente en el directorio, para que la
  /// próxima vez se pueda agendar en dos toques. Localiza al cliente
  /// por `clientId` o, si no, por nombre (sin distinguir mayúsculas);
  /// si no existía lo crea con los datos de la cita. Devuelve el id,
  /// que se guarda en la propia cita.
  ///
  /// Al que ya existía se le actualiza el teléfono (si la cita trae
  /// uno) y los datos de prefill: lo último manda.
  Future<String> linkAppointmentClient(
    Appointment appointment, {
    String clientId = '',
  }) async {
    final name = appointment.clientName.trim();
    if (name.isEmpty) return '';

    final all = load();
    Client? match;
    for (final client in all) {
      if (clientId.isNotEmpty && client.id == clientId) {
        match = client;
        break;
      }
    }
    if (match == null) {
      final needle = _fold(name);
      for (final client in all) {
        if (_fold(client.name) == needle) {
          match = client;
          break;
        }
      }
    }

    if (match == null) {
      final client = Client(
        name: name,
        phone: appointment.clientPhone,
        defaultService: appointment.service,
        defaultPrice: appointment.price,
        currency: appointment.currency,
      );
      await save(client);
      return client.id;
    }

    if (appointment.clientPhone.isNotEmpty) {
      match.phone = appointment.clientPhone;
    }
    match
      ..defaultService = appointment.service
      ..defaultPrice = appointment.price
      ..currency = appointment.currency;
    await save(match);
    return match.id;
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

/// Minúsculas sin acentos ni eñes, para emparejar nombres tecleados
/// de memoria: "Perez" y "Pérez" son la misma persona.
String _fold(String value) {
  var out = value.toLowerCase();
  const from = 'áàäéèëíìïóòöúùüñ';
  const to = 'aaaeeeeiiiiooouuun';
  for (var i = 0; i < from.length; i++) {
    out = out.replaceAll(from[i], to[i]);
  }
  return out;
}
