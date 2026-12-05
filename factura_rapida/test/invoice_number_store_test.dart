import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/invoice_number_store.dart';

void main() {
  test('la primera factura recibe 00001 y luego sigue en orden', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceNumberStore(prefs);

    expect(store.lastAssigned, 0);
    expect(store.next, 1);

    expect(await store.reserve(), '00001');
    expect(await store.reserve(), '00002');
    expect(await store.reserve(), '00003');
    expect(store.lastAssigned, 3);
  });

  test('el folio se formatea con cinco dígitos', () {
    expect(InvoiceNumberStore.format(7), '00007');
    expect(InvoiceNumberStore.format(42), '00042');
    expect(InvoiceNumberStore.format(12345), '12345');
  });

  test('el contador sobrevive a reiniciar la app', () async {
    SharedPreferences.setMockInitialValues({});
    var prefs = await SharedPreferences.getInstance();
    await InvoiceNumberStore(prefs).reserve();
    await InvoiceNumberStore(prefs).reserve();

    // Nueva instancia con las mismas preferencias: el folio no se repite.
    prefs = await SharedPreferences.getInstance();
    expect(await InvoiceNumberStore(prefs).reserve(), '00003');
  });
}
