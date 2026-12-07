import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:xpress_menu/app.dart';
import 'package:xpress_menu/core/storage/logo_store.dart';
import 'package:xpress_menu/core/storage/menu_store.dart';
import 'package:xpress_menu/core/storage/settings_store.dart';
import 'package:xpress_menu/models/menu_item.dart';

Future<App> _pumpApp(WidgetTester tester, {String raw = ''}) async {
  SharedPreferences.setMockInitialValues(raw.isEmpty ? {} : {'menu_data': raw});
  final prefs = await SharedPreferences.getInstance();
  final app = App(
    settings: SettingsStore(prefs),
    menu: MenuStore(prefs),
    logo: LogoStore('business_logo.png'),
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('el splash abre la carta', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Tu carta, siempre lista'), findsOneWidget);

    await tester.tap(find.text('Ver la carta'));
    await tester.pumpAndSettle();

    expect(find.text('XpressMenu'), findsOneWidget);
    expect(find.text('Tu carta está vacía'), findsOneWidget);
  });

  testWidgets('la carta muestra categorías, platos y precios', (tester) async {
    final data = MenuData(
      config: const MenuConfig(businessName: 'El Buen Sabor', currency: 'RD\$'),
      categories: const [MenuCategory(id: 'c1', name: 'Platos fuertes')],
      items: const [
        MenuItem(
          id: 'i1',
          categoryId: 'c1',
          name: 'La Bandera',
          price: 250,
          description: 'Arroz, frijoles y pollo',
          note: 'Recomendado',
        ),
        MenuItem(
          id: 'i2',
          categoryId: 'c1',
          name: 'Sancocho',
          price: 300,
          allergens: ['gluten'],
        ),
      ],
    );
    await _pumpApp(tester, raw: data.encode());

    await tester.tap(find.text('Ver la carta'));
    await tester.pumpAndSettle();

    expect(find.text('El Buen Sabor'), findsOneWidget);
    expect(find.text('Platos fuertes'), findsOneWidget);
    expect(find.text('La Bandera'), findsOneWidget);
    expect(find.text('RD\$ 250.00'), findsOneWidget);
    expect(find.text('RD\$ 300.00'), findsOneWidget);
    expect(find.text('Arroz, frijoles y pollo'), findsOneWidget);
    expect(find.text('Recomendado'), findsOneWidget);
  });

  testWidgets('se crea una categoría desde el estado vacío', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Ver la carta'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nueva categoría'));
    await tester.pumpAndSettle();
    // El primer toque abre la pantalla de categorías; el segundo, el
    // diálogo para nombrar la nueva.
    await tester.tap(find.text('Nueva categoría').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Bebidas');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Bebidas'), findsOneWidget);
    expect(find.text('Tu carta está vacía'), findsNothing);
  });

  testWidgets('se agrega un plato y aparece en la carta', (tester) async {
    final data = MenuData(
      categories: const [MenuCategory(id: 'c1', name: 'Comida')],
    );
    await _pumpApp(tester, raw: data.encode());
    await tester.tap(find.text('Ver la carta'));
    await tester.pumpAndSettle();

    // La carta con categorías sin platos muestra la invitación.
    await tester.tap(find.text('Agregar plato'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Mangú');
    await tester.enterText(find.byType(TextField).at(1), '150');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Mangú'), findsWidgets);
    expect(find.text('RD\$ 150.00'), findsOneWidget);
  });
}
