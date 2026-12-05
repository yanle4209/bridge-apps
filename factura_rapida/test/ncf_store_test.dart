import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/ncf_store.dart';

void main() {
  test('las secuencias empiezan en 1 y no se reutilizan', () async {
    SharedPreferences.setMockInitialValues({});
    final store = NcfStore(await SharedPreferences.getInstance());

    expect(store.lastAssigned(NcfType.b02), 0);
    expect(store.next(NcfType.b02), 1);

    await store.reserve(NcfType.b02);
    expect(store.lastAssigned(NcfType.b02), 1);

    // Anular una factura no devuelve el número.
    await store.reserve(NcfType.b04);
    expect(store.lastAssigned(NcfType.b02), 1);
    expect(store.next(NcfType.b02), 2);
  });

  test('cada tipo mantiene su propia secuencia', () async {
    SharedPreferences.setMockInitialValues({});
    final store = NcfStore(await SharedPreferences.getInstance());

    await store.reserve(NcfType.b01);
    await store.reserve(NcfType.b01);
    await store.reserve(NcfType.b02);

    expect(store.lastAssigned(NcfType.b01), 2);
    expect(store.lastAssigned(NcfType.b02), 1);
    expect(store.lastAssigned(NcfType.b04), 0);
  });

  test('el NCF formateado tiene 13 caracteres con ceros', () async {
    expect(NcfStore.format(NcfType.b02, 1), 'B020000000001');
    expect(NcfStore.format(NcfType.b01, 4521), 'B010000004521');
    expect(NcfStore.format(NcfType.b04, 9), 'B040000000009');

    SharedPreferences.setMockInitialValues({});
    final store = NcfStore(await SharedPreferences.getInstance());
    final ncf = await store.reserve(NcfType.b02);
    expect(ncf, hasLength(13));
    expect(ncf, startsWith('B02'));
  });

  test('sobrevive a un valor corrupto en preferencias', () async {
    SharedPreferences.setMockInitialValues({'ncf_sequences_v1': 'basura'});
    final store = NcfStore(await SharedPreferences.getInstance());

    expect(store.lastAssigned(NcfType.b01), 0);
    await store.reserve(NcfType.b01);
    expect(store.lastAssigned(NcfType.b01), 1);
  });

  test('el tipo por defecto es consumidor final', () {
    expect(NcfTypeX.parse(null), NcfType.b02);
    expect(NcfTypeX.parse('B01'), NcfType.b01);
    expect(NcfTypeX.parse('no existe'), NcfType.b02);
  });
}
