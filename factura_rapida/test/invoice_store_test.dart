import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/invoice_store.dart';
import 'package:factura_rapida/models/invoice.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('sin borrador devuelve null', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(InvoiceStore(prefs).load(), isNull);
  });

  test('guarda y recupera el borrador', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceStore(prefs);

    await store.save(
      Invoice(
        clientName: 'Cliente',
        currency: Currency.dop,
        items: [InvoiceItem(description: 'Ítem', quantity: 2, unitPrice: 10)],
      ),
    );

    final draft = store.load();
    expect(draft, isNotNull);
    expect(draft!.clientName, 'Cliente');
    expect(draft.currency, Currency.dop);
    expect(draft.items.single.description, 'Ítem');
    expect(draft.total, 20); // sin impuestos por defecto
  });

  test('descarta el borrador', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceStore(prefs);

    await store.save(Invoice(clientName: 'Cliente'));
    await store.clear();

    expect(store.load(), isNull);
  });

  test('un borrador corrupto no rompe la app', () async {
    SharedPreferences.setMockInitialValues({'invoice_draft_v1': '{no es json'});
    final prefs = await SharedPreferences.getInstance();

    expect(InvoiceStore(prefs).load(), isNull);
  });
}
