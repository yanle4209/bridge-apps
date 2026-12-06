import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citas_turnos/core/storage/appointment_store.dart';
import 'package:citas_turnos/models/appointment.dart';

Appointment _appointment({
  String id = '',
  String client = 'Ana',
  String service = 'Corte',
  DateTime? start,
  AppointmentStatus status = AppointmentStatus.pending,
}) {
  return Appointment(
    id: id.isEmpty ? null : id,
    clientName: client,
    service: service,
    start: start ?? DateTime(2026, 12, 5, 10, 0),
    status: status,
  );
}

void main() {
  test('guardar y leer devuelve la cita', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore(await SharedPreferences.getInstance());

    await store.save(_appointment(client: 'Ana'));
    expect(store.load(), hasLength(1));
    expect(store.load().single.clientName, 'Ana');
  });

  test('guardar dos veces la misma cita la reemplaza', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore(await SharedPreferences.getInstance());

    final appointment = _appointment(id: 'fija', client: 'Ana');
    await store.save(appointment);
    appointment.clientName = 'Ana María';
    await store.save(appointment);

    expect(store.load(), hasLength(1));
    expect(store.load().single.clientName, 'Ana María');
  });

  test('la agenda sale ordenada de la más próxima a la más lejana', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore(await SharedPreferences.getInstance());

    await store.save(
      _appointment(client: 'Tarde', start: DateTime(2026, 12, 5, 17)),
    );
    await store.save(
      _appointment(client: 'Temprano', start: DateTime(2026, 12, 5, 9)),
    );
    await store.save(
      _appointment(client: 'Mañana', start: DateTime(2026, 12, 6, 9)),
    );

    expect(store.load().map((a) => a.clientName), [
      'Temprano',
      'Tarde',
      'Mañana',
    ]);
  });

  test('forDay solo trae las citas de ese día', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore(await SharedPreferences.getInstance());

    await store.save(
      _appointment(client: 'Hoy', start: DateTime(2026, 12, 5, 10)),
    );
    await store.save(
      _appointment(client: 'Hoy tarde', start: DateTime(2026, 12, 5, 18)),
    );
    await store.save(
      _appointment(client: 'Otro día', start: DateTime(2026, 12, 6, 10)),
    );

    final day = store.forDay(DateTime(2026, 12, 5));
    expect(day.map((a) => a.clientName), ['Hoy', 'Hoy tarde']);
  });

  test('la búsqueda encuentra por cliente o servicio', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore(await SharedPreferences.getInstance());

    await store.save(_appointment(client: 'Ana Pérez', service: 'Corte'));
    await store.save(_appointment(client: 'Luis', service: 'Color'));

    expect(store.search('pérez'), hasLength(1));
    expect(store.search('color'), hasLength(1));
    expect(store.search(''), hasLength(2));
    expect(store.search('no existe'), isEmpty);
  });

  test('remove borra por id', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppointmentStore(await SharedPreferences.getInstance());

    final a = _appointment(id: 'a', client: 'Ana');
    final b = _appointment(id: 'b', client: 'Luis');
    await store.save(a);
    await store.save(b);

    await store.remove('a');
    expect(store.load().single.clientName, 'Luis');
  });

  test('un valor corrupto en preferencias devuelve lista vacía', () async {
    SharedPreferences.setMockInitialValues({'appointments_v1': 'no es json'});
    final store = AppointmentStore(await SharedPreferences.getInstance());
    expect(store.load(), isEmpty);
  });
}
