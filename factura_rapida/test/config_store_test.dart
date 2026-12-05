import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/config_store.dart';
import 'package:factura_rapida/core/storage/ncf_store.dart';

void main() {
  test('valores por defecto: sin link, plantilla clásica, sin aviso', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ConfigStore(await SharedPreferences.getInstance());

    expect(store.paymentLink, '');
    expect(store.template, PdfTemplate.classic);
    expect(store.reminderEnabled, isFalse);
    expect(store.reminderDay, 1);
    expect(store.ncfEnabled, isFalse);
    expect(store.ncfDefault, 'B02');
  });

  test('guarda y recupera el enlace de pago sin espacios', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ConfigStore(await SharedPreferences.getInstance());

    await store.setPaymentLink('  https://buy.stripe.com/abc  ');
    expect(store.paymentLink, 'https://buy.stripe.com/abc');
  });

  test('la plantilla elegida sobrevive a un reinicio', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ConfigStore(await SharedPreferences.getInstance());
    await store.setTemplate(PdfTemplate.minimal);

    final again = ConfigStore(await SharedPreferences.getInstance());
    expect(again.template, PdfTemplate.minimal);
  });

  test('una plantilla desconocida cae en la clásica', () async {
    SharedPreferences.setMockInitialValues({'cfg_pdf_template_v1': 'x'});
    final store = ConfigStore(await SharedPreferences.getInstance());
    expect(store.template, PdfTemplate.classic);
  });

  test('el día del aviso se limita a 1-28', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ConfigStore(await SharedPreferences.getInstance());

    await store.setReminderDay(99);
    expect(store.reminderDay, 28);
    await store.setReminderDay(0);
    expect(store.reminderDay, 1);
  });

  test('el tipo de NCF por defecto solo admite B01 o B02', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ConfigStore(await SharedPreferences.getInstance());

    await store.setNcfDefault('B01');
    expect(store.ncfDefault, 'B01');
    expect(NcfTypeX.parse(store.ncfDefault), NcfType.b01);
    await store.setNcfDefault('B04');
    expect(
      store.ncfDefault,
      'B02',
      reason: 'la nota de crédito no se ofrece como tipo por defecto',
    );
    await store.setNcfDefault('XYZ');
    expect(store.ncfDefault, 'B02');
  });
}
