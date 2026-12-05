import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/client_store.dart';
import 'package:factura_rapida/models/client.dart';
import 'package:factura_rapida/models/invoice.dart';

void main() {
  test('guarda, lista y elimina clientes', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    expect(store.load(), isEmpty);

    await store.save(Client(name: 'Ana Pérez', taxId: '131-4567890'));
    await store.save(Client(name: 'Luis Gómez'));

    final all = store.load();
    expect(all.map((c) => c.name), ['Ana Pérez', 'Luis Gómez']);

    await store.remove(all.first.id);
    expect(store.load().map((c) => c.name), ['Luis Gómez']);
  });

  test('actualizar un cliente no lo duplica', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    final client = Client(name: 'Ana');
    await store.save(client);
    client.phone = '809-555-0100';
    await store.save(client);

    final all = store.load();
    expect(all, hasLength(1));
    expect(all.single.phone, '809-555-0100');
  });

  test('busca por nombre o RNC sin distinguir mayúsculas', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    await store.save(Client(name: 'Ana Pérez', taxId: '131-4567890'));
    await store.save(Client(name: 'Luis Gómez', taxId: '001-1234567'));

    expect(store.search('ana').map((c) => c.name), ['Ana Pérez']);
    expect(store.search('4567890').map((c) => c.name), ['Ana Pérez']);
    expect(store.search(''), hasLength(2));
    expect(store.search('no existe'), isEmpty);
  });

  test('conserva los productos habituales del cliente', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ClientStore(await SharedPreferences.getInstance());

    await store.save(
      Client(
        name: 'Ana',
        defaultItems: [
          InvoiceItem(description: 'Diseño', quantity: 2, unitPrice: 1500),
        ],
      ),
    );

    final loaded = store.load().single;
    expect(loaded.defaultItems.single.description, 'Diseño');
    expect(loaded.defaultItems.single.quantity, 2);
  });
}
