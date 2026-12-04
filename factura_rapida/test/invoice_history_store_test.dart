import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/invoice_history_store.dart';
import 'package:factura_rapida/models/invoice.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('sin historial devuelve una lista vacía', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(InvoiceHistoryStore(prefs).load(), isEmpty);
  });

  test('guarda las emitidas con la más reciente primero', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceHistoryStore(prefs);

    await store.save(Invoice(clientName: 'Primera'));
    await store.save(Invoice(clientName: 'Segunda'));

    final list = store.load();
    expect(list.map((invoice) => invoice.clientName), ['Segunda', 'Primera']);
  });

  test('reemitir la misma factura la reemplaza en vez de duplicarla', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceHistoryStore(prefs);

    final invoice = Invoice(clientName: 'Cliente', notes: 'v1');
    await store.save(invoice);
    await store.save(
      Invoice(id: invoice.id, clientName: 'Cliente', notes: 'v2'),
    );

    final list = store.load();
    expect(list, hasLength(1));
    expect(list.single.notes, 'v2');
  });

  test('elimina una factura del historial', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceHistoryStore(prefs);

    final keep = Invoice(clientName: 'Queda');
    final remove = Invoice(clientName: 'Se va');
    await store.save(keep);
    await store.save(remove);

    await store.remove(remove.id);

    final list = store.load();
    expect(list, hasLength(1));
    expect(list.single.id, keep.id);
  });

  test('un historial corrupto no rompe la app', () async {
    SharedPreferences.setMockInitialValues({
      'invoice_history_v1': '{no es json',
    });
    final prefs = await SharedPreferences.getInstance();

    expect(InvoiceHistoryStore(prefs).load(), isEmpty);
  });
}
