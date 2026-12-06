import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/appointment.dart';

/// Agenda de citas guardadas: JSON en preferencias, sin backend.
///
/// La lista completa se relee en cada acceso (como el historial de
/// facturas): el volumen de una agenda personal cabe con holgura y así
/// no hay estado desincronizado entre pantallas.
class AppointmentStore {
  AppointmentStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'appointments_v1';

  /// Todas las citas, de la más próxima a la más lejana.
  List<Appointment> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final appointments =
          list
              .map(
                (entry) => Appointment.fromJson(entry as Map<String, dynamic>),
              )
              .toList()
            ..sort((a, b) => a.start.compareTo(b.start));
      return appointments;
    } catch (_) {
      return [];
    }
  }

  /// Citas de un día concreto (ignora la hora), ordenadas por hora.
  List<Appointment> forDay(DateTime day) =>
      load()
          .where(
            (appointment) =>
                appointment.start.year == day.year &&
                appointment.start.month == day.month &&
                appointment.start.day == day.day,
          )
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  /// Busca por cliente o servicio, para el buscador del historial.
  List<Appointment> search(String query) {
    final all = load();
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return all;
    return all
        .where(
          (appointment) =>
              appointment.clientName.toLowerCase().contains(needle) ||
              appointment.service.toLowerCase().contains(needle),
        )
        .toList();
  }

  /// Guarda la cita; si ya existe una con su id la reemplaza.
  Future<void> save(Appointment appointment) async {
    final list = load();
    final index = list.indexWhere((entry) => entry.id == appointment.id);
    if (index >= 0) {
      list[index] = appointment;
    } else {
      list.add(appointment);
    }
    await _persist(list);
  }

  Future<void> remove(String id) async {
    final list = load()..removeWhere((entry) => entry.id == id);
    await _persist(list);
  }

  Future<void> _persist(List<Appointment> list) {
    final encoded = jsonEncode(
      list.map((appointment) => appointment.toJson()).toList(),
    );
    return _prefs.setString(_key, encoded);
  }
}
