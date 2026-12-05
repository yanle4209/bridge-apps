import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/backup_store.dart';

void main() {
  test('exporta y restaura todos los valores', () async {
    SharedPreferences.setMockInitialValues({
      'locale': 'en',
      'themeMode': 'dark',
      'clients_v1': '[]',
      'invoice_number_v1': 7,
      'flag': true,
      'ratio': 1.5,
    });
    final prefs = await SharedPreferences.getInstance();
    final json = await BackupStore(prefs).exportJson();

    SharedPreferences.setMockInitialValues({});
    final empty = await SharedPreferences.getInstance();
    expect(await BackupStore(empty).importJson(json), isTrue);

    expect(empty.getString('locale'), 'en');
    expect(empty.getString('themeMode'), 'dark');
    expect(empty.getInt('invoice_number_v1'), 7);
    expect(empty.getBool('flag'), isTrue);
    expect(empty.getDouble('ratio'), 1.5);
  });

  test('la importación borra lo que había antes', () async {
    SharedPreferences.setMockInitialValues({'clave_vieja': 'basura'});
    final prefs = await SharedPreferences.getInstance();
    final json = await BackupStore(prefs).exportJson();

    SharedPreferences.setMockInitialValues({'otra_vieja': 'también'});
    final other = await SharedPreferences.getInstance();
    await BackupStore(other).importJson(json);

    expect(other.getString('otra_vieja'), isNull);
    expect(other.getString('clave_vieja'), 'basura');
  });

  test('rechaza archivos que no son un respaldo', () async {
    SharedPreferences.setMockInitialValues({});
    final store = BackupStore(await SharedPreferences.getInstance());

    expect(await store.importJson('no es json'), isFalse);
    expect(await store.importJson('{"otra": "cosa"}'), isFalse);
    expect(await store.importJson('[]'), isFalse);
  });

  test('conserva el formato de tipos tras el ciclo completo', () async {
    SharedPreferences.setMockInitialValues({
      'entero': 3,
      'decimal': 2.75,
      'lista': ['a', 'b'],
    });
    final prefs = await SharedPreferences.getInstance();
    final json = await BackupStore(prefs).exportJson();

    SharedPreferences.setMockInitialValues({});
    final empty = await SharedPreferences.getInstance();
    await BackupStore(empty).importJson(json);

    expect(empty.getInt('entero'), 3);
    expect(empty.getDouble('decimal'), 2.75);
    expect(empty.getStringList('lista'), ['a', 'b']);
  });
}
