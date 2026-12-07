import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:xpress_menu/core/pdf/menu_pdf.dart';
import 'package:xpress_menu/core/storage/logo_store.dart';
import 'package:xpress_menu/l10n/app_strings.dart';
import 'package:xpress_menu/models/menu_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final data = MenuData(
    config: const MenuConfig(
      businessName: 'El Buen Sabor',
      footer: 'Abierto de 7am a 10pm · Precios en RD\$',
    ),
    categories: const [
      MenuCategory(id: 'c1', name: 'Platos fuertes'),
      MenuCategory(id: 'c2', name: 'Bebidas'),
    ],
    items: const [
      MenuItem(
        id: 'i1',
        categoryId: 'c1',
        name: 'La Bandera',
        price: 250,
        description: 'Arroz, frijoles y pollo guisado',
        note: 'Recomendado',
      ),
      MenuItem(
        id: 'i2',
        categoryId: 'c1',
        name: 'Sancocho de siete carnes',
        price: 350,
        allergens: ['gluten', 'apio'],
      ),
      MenuItem(
        id: 'i3',
        categoryId: 'c2',
        name: 'Morir soñando',
        price: 80,
        available: false,
      ),
    ],
  );

  test('genera la carta en PDF (español)', () async {
    final bytes = await MenuPdf.build(
      data,
      LogoStore('business_logo.png'),
      strings: const AppStrings(Locale('es')),
    );
    final header = String.fromCharCodes(bytes.sublist(0, 4));
    expect(header, '%PDF');
    expect(bytes.length, greaterThan(1500));
  });

  test('genera la carta en PDF (inglés)', () async {
    final bytes = await MenuPdf.build(
      data,
      LogoStore('business_logo.png'),
      strings: const AppStrings(Locale('en')),
    );
    expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
  });
}
