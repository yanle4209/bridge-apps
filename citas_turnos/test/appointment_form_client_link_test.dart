import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citas_turnos/core/storage/appointment_store.dart';
import 'package:citas_turnos/core/storage/client_store.dart';
import 'package:citas_turnos/core/storage/config_store.dart';
import 'package:citas_turnos/core/storage/pro_store.dart';
import 'package:citas_turnos/core/storage/settings_store.dart';
import 'package:citas_turnos/features/appointment/appointment_form_screen.dart';
import 'package:citas_turnos/l10n/app_strings.dart';

/// El formulario alimenta el directorio de clientes solo: lo que se
/// teclea al crear una cita queda guardado (o enlazado si ya existía),
/// con el id en la cita. Esto lo prueba de punta a punta sin emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Las pruebas no traen el plugin de notificaciones: se registra una
  // plataforma falsa para que guardar no reviente al tocar el aviso.
  setUp(() {
    FlutterLocalNotificationsPlatform.instance = _FakeNotifications();
  });

  testWidgets('guardar una cita mete al cliente en el directorio', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'cfg_reminder_enabled_v1': false});
    final prefs = await SharedPreferences.getInstance();
    final clients = ClientStore(prefs);
    final store = AppointmentStore(prefs);

    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: const [
          AppStrings.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: AppointmentFormScreen(
          store: store,
          clients: clients,
          pro: ProStore(prefs),
          config: ConfigStore(prefs),
          settings: SettingsStore(prefs),
          initialDay: DateTime.now(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre del cliente'),
      'Rosa Martínez',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Teléfono'),
      '809-555-0177',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Servicio'),
      'Manicura',
    );

    final save = find.text('Guardar cita');
    await tester.scrollUntilVisible(
      save,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final directory = clients.load();
    expect(directory, hasLength(1), reason: 'el cliente debe quedar guardado');
    expect(directory.single.name, 'Rosa Martínez');
    expect(directory.single.phone, '809-555-0177');
    expect(directory.single.defaultService, 'Manicura');

    final saved = store.load();
    expect(saved, hasLength(1));
    expect(
      saved.single.clientId,
      directory.single.id,
      reason: 'la cita debe apuntar al cliente del directorio',
    );
  });
}

/// Plataforma de notificaciones de mentira: no hace nada, pero basta
/// para que el guardado pueda recorrer su camino de programar avisos.
class _FakeNotifications extends FlutterLocalNotificationsPlatform {
  @override
  Future<void> cancel({required int id}) async {}

  @override
  Future<void> cancelAll() async {}
}
