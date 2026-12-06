import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citas_turnos/core/storage/backup_store.dart';

void main() {
  test('exporta y restaura todos los valores', () async {
    SharedPreferences.setMockInitialValues({
      'locale': 'en',
      'themeMode': 'dark',
      'appointments_v1': '[]',
      'cfg_reminder_minutes_v1': 15,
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
    expect(empty.getString('appointments_v1'), '[]');
    expect(empty.getInt('cfg_reminder_minutes_v1'), 15);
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

    expect(await store.importJson('hola mundo'), isFalse);
    expect(await store.importJson('{"format":"otra-app"}'), isFalse);
    expect(await store.importJson('{"format":"citas_turnos-backup"}'), isFalse);
  });

  test('el respaldo declara el formato y la versión', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final json = await BackupStore(prefs).exportJson();

    expect(json, contains('"format": "citas_turnos-backup"'));
    expect(json, contains('"version": 1'));
  });
}
