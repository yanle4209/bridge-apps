import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:xpress_menu/core/format/money.dart';
import 'package:xpress_menu/core/storage/menu_store.dart';
import 'package:xpress_menu/models/menu_item.dart';

void main() {
  late MenuStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    store = MenuStore(prefs);
  });

  group('Money', () {
    test('formatea con el símbolo elegido', () {
      expect(Money.format(1250.5, 'RD\$'), 'RD\$ 1,250.50');
      expect(Money.format(0, '\$'), '\$ 0.00');
    });

    test('parsea lo que escribe el usuario', () {
      expect(Money.parse('1250'), 1250);
      expect(Money.parse('1250.50'), 1250.50);
      expect(Money.parse('1,250.00'), 1250);
      expect(Money.parse('1.250,00'), 1250);
      expect(Money.parse('12,50'), 12.5);
      expect(Money.parse('RD\$ 999'), 999);
      expect(Money.parse(''), isNull);
      expect(Money.parse('abc'), isNull);
    });
  });

  group('MenuStore', () {
    test('crea, renombra y borra categorías con sus platos', () async {
      await store.addCategory('Bebidas');
      await store.addCategory('Platos');
      expect(store.categories, hasLength(2));

      final drinks = store.categories.first;
      await store.renameCategory(drinks.id, 'Bebidas frías');
      expect(store.categories.first.name, 'Bebidas frías');

      await store.upsertItem(
        MenuItem(
          id: 'i1',
          categoryId: drinks.id,
          name: 'Morir soñando',
          price: 80,
        ),
      );
      expect(store.itemsOf(drinks.id), hasLength(1));

      await store.deleteCategory(drinks.id);
      expect(store.categories.map((c) => c.name), ['Platos']);
      expect(store.items, isEmpty);
    });

    test('reordena categorías', () async {
      await store.addCategory('A');
      await store.addCategory('B');
      await store.reorderCategories(1, 0);
      expect(store.categories.map((c) => c.name), ['B', 'A']);
    });

    test('upsert agrega y actualiza platos', () async {
      await store.addCategory('Comida');
      final categoryId = store.categories.first.id;

      await store.upsertItem(
        MenuItem(id: 'x', categoryId: categoryId, name: 'Mangú', price: 150),
      );
      await store.upsertItem(
        MenuItem(
          id: 'x',
          categoryId: categoryId,
          name: 'Mangú con los tres golpes',
          price: 180,
        ),
      );
      expect(store.items, hasLength(1));
      expect(store.items.single.name, 'Mangú con los tres golpes');

      await store.deleteItem('x');
      expect(store.items, isEmpty);
    });

    test('busca por nombre y descripción', () async {
      await store.addCategory('C');
      final categoryId = store.categories.first.id;
      await store.upsertItem(
        MenuItem(
          id: 'a',
          categoryId: categoryId,
          name: 'La Bandera',
          price: 250,
          description: 'Arroz, frijoles y pollo',
        ),
      );
      await store.upsertItem(
        MenuItem(
          id: 'b',
          categoryId: categoryId,
          name: 'Chimichurri',
          price: 120,
        ),
      );

      expect(store.search('bandera'), hasLength(1));
      expect(store.search('FRIJOLES'), hasLength(1));
      expect(store.search('pollo'), hasLength(1));
      expect(store.search('pizza'), isEmpty);
      expect(store.search('  '), isEmpty);
    });

    test('sobrevive a un JSON corrupto', () async {
      SharedPreferences.setMockInitialValues({'menu_data': '{no es json'});
      final prefs = await SharedPreferences.getInstance();
      final broken = MenuStore(prefs);
      expect(broken.items, isEmpty);
      expect(broken.categories, isEmpty);
    });

    test('la carta viaja ida y vuelta por JSON', () async {
      await store.addCategory('Postres');
      await store.setConfig(
        const MenuConfig(
          businessName: 'El Buen Sabor',
          currency: '\$',
          showDescriptions: false,
          footer: 'Abierto 7am–10pm',
        ),
      );
      await store.upsertItem(
        MenuItem(
          id: 'p',
          categoryId: store.categories.first.id,
          name: 'Habichuelas con dulce "de la casa"',
          price: 60,
          allergens: ['lacteos', 'gluten'],
          note: 'Recomendado',
        ),
      );

      final raw = store.data.encode();
      final back = MenuData.decode(raw);
      expect(back.config.businessName, 'El Buen Sabor');
      expect(back.config.currency, '\$');
      expect(back.config.showDescriptions, isFalse);
      expect(back.items.single.name, contains('"de la casa"'));
      expect(back.items.single.allergens, ['lacteos', 'gluten']);
      expect(back.items.single.note, 'Recomendado');
    });
  });

  group('AllergenCatalog', () {
    test('tiene los 14 alérgenos con etiquetas es/en', () {
      expect(AllergenCatalog.ids, hasLength(14));
      expect(AllergenCatalog.label('gluten', isEs: true), 'Gluten');
      expect(AllergenCatalog.label('lacteos', isEs: true), 'Lácteos');
      expect(AllergenCatalog.label('lacteos', isEs: false), 'Milk');
      expect(AllergenCatalog.label('otra', isEs: true), 'otra');
    });
  });
}
