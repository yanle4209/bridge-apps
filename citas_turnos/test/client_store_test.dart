import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citas_turnos/core/storage/client_store.dart';
import 'package:citas_turnos/models/appointment.dart';
import 'package:citas_turnos/models/client.dart';

void main() {
  test('guardar y leer devuelve el cliente', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    await store.save(Client(name: 'Ana Pérez', phone: '809-555-0100'));
    expect(store.load(), hasLength(1));
    expect(store.load().single.name, 'Ana Pérez');
  });

  test('guardar dos veces el mismo cliente lo reemplaza', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    final client = Client(id: 'fija', name: 'Ana');
    await store.save(client);
    client.name = 'Ana María';
    await store.save(client);

    expect(store.load(), hasLength(1));
    expect(store.load().single.name, 'Ana María');
  });

  test('la lista sale ordenada por nombre', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    await store.save(Client(name: 'Zulema'));
    await store.save(Client(name: 'ana'));

    expect(store.load().map((c) => c.name), ['ana', 'Zulema']);
  });

  test('la búsqueda encuentra por nombre y por teléfono', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    await store.save(Client(name: 'Ana Pérez', phone: '809-555-0100'));
    await store.save(Client(name: 'Luis', phone: '829-555-0100'));

    expect(store.search('pérez'), hasLength(1));
    expect(store.search('8295550100'), hasLength(1));
    expect(store.search(''), hasLength(2));
    expect(store.search('nadie'), isEmpty);
  });

  test('remove borra por id', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    await store.save(Client(id: 'a', name: 'Ana'));
    await store.save(Client(id: 'b', name: 'Luis'));

    await store.remove('a');
    expect(store.load().single.name, 'Luis');
  });

  test('un valor corrupto en preferencias devuelve lista vacía', () async {
    SharedPreferences.setMockInitialValues({'clients_v1': '{corrupto'});
    final store = ClientStore(await SharedPreferences.getInstance());
    expect(store.load(), isEmpty);
  });

  group('linkAppointmentClient', () {
    Appointment makeAppointment({
      String client = 'Ana Pérez',
      String phone = '809-555-0100',
      String service = 'Corte',
      double price = 450,
      Currency currency = Currency.dop,
    }) {
      return Appointment(
        clientName: client,
        clientPhone: phone,
        service: service,
        price: price,
        currency: currency,
        start: DateTime(2026, 12, 5, 10),
      );
    }

    test('crea el cliente cuando nadie lo había guardado', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ClientStore(await SharedPreferences.getInstance());

      final id = await store.linkAppointmentClient(makeAppointment());

      expect(id, isNotEmpty);
      final client = store.load().single;
      expect(client.id, id);
      expect(client.name, 'Ana Pérez');
      expect(client.phone, '809-555-0100');
      // Los datos de la cita quedan como prefill de la próxima.
      expect(client.defaultService, 'Corte');
      expect(client.defaultPrice, 450);
      expect(client.currency, Currency.dop);
    });

    test('enlaza con el que ya existía en vez de duplicarlo', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ClientStore(await SharedPreferences.getInstance());
      await store.save(Client(name: 'Ana Pérez', phone: '809-555-0100'));

      final id = await store.linkAppointmentClient(makeAppointment());

      expect(store.load(), hasLength(1));
      expect(store.load().single.id, id);
      expect(store.load().single.defaultService, 'Corte');
    });

    test('empareja el nombre sin distinguir mayúsculas ni acentos', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ClientStore(await SharedPreferences.getInstance());
      await store.save(Client(name: 'ANA perez'));

      await store.linkAppointmentClient(makeAppointment(client: 'Ana Pérez'));

      expect(store.load(), hasLength(1));
    });

    test('el id de la cita enlaza aunque el nombre haya cambiado', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ClientStore(await SharedPreferences.getInstance());
      final saved = Client(id: 'fija', name: 'Ana');
      await store.save(saved);

      final id = await store.linkAppointmentClient(
        makeAppointment(client: 'Ana María'),
        clientId: 'fija',
      );

      expect(id, 'fija');
      expect(store.load(), hasLength(1));
      // El nombre no lo toca la cita: se edita en el directorio.
      expect(store.load().single.name, 'Ana');
    });

    test('actualiza el teléfono solo si la cita trae uno', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ClientStore(await SharedPreferences.getInstance());
      await store.save(Client(name: 'Ana Pérez', phone: '809-555-0100'));

      await store.linkAppointmentClient(makeAppointment(phone: ''));
      expect(store.load().single.phone, '809-555-0100');

      await store.linkAppointmentClient(makeAppointment(phone: '829-555-0100'));
      expect(store.load().single.phone, '829-555-0100');
    });

    test('una cita sin cliente no toca el directorio', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ClientStore(await SharedPreferences.getInstance());

      final id = await store.linkAppointmentClient(
        makeAppointment(client: '  '),
      );

      expect(id, isEmpty);
      expect(store.load(), isEmpty);
    });
  });
}
