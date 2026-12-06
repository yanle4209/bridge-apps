import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citas_turnos/app.dart';
import 'package:citas_turnos/core/storage/appointment_store.dart';
import 'package:citas_turnos/core/storage/backup_store.dart';
import 'package:citas_turnos/core/storage/client_store.dart';
import 'package:citas_turnos/core/storage/config_store.dart';
import 'package:citas_turnos/core/storage/logo_store.dart';
import 'package:citas_turnos/core/storage/pro_store.dart';
import 'package:citas_turnos/core/storage/settings_store.dart';

void main() {
  testWidgets('la app arranca sin excepciones', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    // La bienvenida ofrece entrar a la agenda.
    expect(find.text('Ver agenda'), findsOneWidget);
  });

  testWidgets('respeta el modo oscuro guardado', (tester) async {
    SharedPreferences.setMockInitialValues({'themeMode': 'dark'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}

Widget _app(SharedPreferences prefs) {
  final logo = LogoStore('business_logo.png');
  return App(
    settings: SettingsStore(prefs),
    appointments: AppointmentStore(prefs),
    clients: ClientStore(prefs),
    pro: ProStore(prefs),
    logo: logo,
    backup: BackupStore(prefs, logo: logo),
    config: ConfigStore(prefs),
  );
}
