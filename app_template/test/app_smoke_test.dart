import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_template/app.dart';
import 'package:app_template/core/storage/settings_store.dart';

void main() {
  testWidgets('la app arranca sin excepciones', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(App(settings: SettingsStore(prefs)));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('respeta el modo oscuro guardado', (tester) async {
    SharedPreferences.setMockInitialValues({'themeMode': 'dark'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(App(settings: SettingsStore(prefs)));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
