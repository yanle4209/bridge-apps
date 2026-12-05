import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/license/license.dart';
import 'package:factura_rapida/core/storage/pro_store.dart';

void main() {
  test('sin código la app no es Pro', () async {
    SharedPreferences.setMockInitialValues({});
    final pro = ProStore(await SharedPreferences.getInstance());

    expect(pro.isPro, isFalse);
    expect(pro.licenseCode, isNull);
  });

  test('activar con un código válido enciende Pro', () async {
    SharedPreferences.setMockInitialValues({});
    final pro = ProStore(await SharedPreferences.getInstance());

    final status = await pro.activate(generateLicense());
    expect(status.isValid, isTrue);
    expect(pro.isPro, isTrue);
    // Se guarda formateado para mostrarlo en Ajustes.
    expect(pro.licenseCode, matches(RegExp(r'^[A-Z0-9]{6}-')));
  });

  test('un código inventado deja Pro apagado y devuelve el error', () async {
    SharedPreferences.setMockInitialValues({});
    final pro = ProStore(await SharedPreferences.getInstance());

    final status = await pro.activate('AAAAAA-BBBBBB-CCCCCC');
    expect(status, LicenseStatus.badMac);
    expect(pro.isPro, isFalse);
  });

  test('la licencia activa persiste entre reinicios', () async {
    SharedPreferences.setMockInitialValues({});
    var prefs = await SharedPreferences.getInstance();
    await ProStore(prefs).activate(generateLicense());

    prefs = await SharedPreferences.getInstance();
    expect(ProStore(prefs).isPro, isTrue);
  });
}
