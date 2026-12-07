import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/menu_item.dart';

/// La carta completa en `shared_preferences` (offline-first, sin backend).
///
/// Un único JSON con ajustes, categorías y platos: la carta es un
/// documento pequeño (decenas de KB) y así los cambios de UI son
/// atómicos.
class MenuStore extends ChangeNotifier {
  MenuStore(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  static const _key = 'menu_data';

  MenuData _data = const MenuData();

  MenuData get data => _data;
  MenuConfig get config => _data.config;
  List<MenuCategory> get categories => _data.categories;
  List<MenuItem> get items => _data.items;

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      _data = MenuData.decode(raw);
    } catch (_) {
      // JSON corrupto: se arranca con la carta vacía en vez de crashear.
      _data = const MenuData();
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_key, _data.encode());
    notifyListeners();
  }

  Future<void> setConfig(MenuConfig config) async {
    _data = _data.copyWith(config: config);
    await _save();
  }

  // ── Categorías ───────────────────────────────────────────────────────

  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _data = _data.copyWith(
      categories: [
        ..._data.categories,
        MenuCategory(id: newId(), name: trimmed),
      ],
    );
    await _save();
  }

  Future<void> renameCategory(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _data = _data.copyWith(
      categories: [
        for (final c in _data.categories)
          c.id == id ? MenuCategory(id: id, name: trimmed) : c,
      ],
    );
    await _save();
  }

  /// Borra la categoría y (confirmado) sus platos.
  Future<void> deleteCategory(String id) async {
    _data = _data.copyWith(
      categories: [
        for (final c in _data.categories)
          if (c.id != id) c,
      ],
      items: [
        for (final i in _data.items)
          if (i.categoryId != id) i,
      ],
    );
    await _save();
  }

  Future<void> reorderCategories(int oldIndex, int newIndex) async {
    final list = [..._data.categories];
    if (oldIndex < 0 || oldIndex >= list.length) return;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex.clamp(0, list.length), item);
    _data = _data.copyWith(categories: list);
    await _save();
  }

  // ── Platos ───────────────────────────────────────────────────────────

  Future<void> upsertItem(MenuItem item) async {
    final exists = _data.items.any((i) => i.id == item.id);
    _data = _data.copyWith(
      items: exists
          ? [for (final i in _data.items) i.id == item.id ? item : i]
          : [..._data.items, item],
    );
    await _save();
  }

  Future<void> deleteItem(String id) async {
    _data = _data.copyWith(
      items: [
        for (final i in _data.items)
          if (i.id != id) i,
      ],
    );
    await _save();
  }

  /// Reemplaza la carta entera (restauración de respaldo).
  Future<void> replaceAll(MenuData data) async {
    _data = data;
    await _save();
  }

  /// Platos de una categoría en el orden de la carta.
  List<MenuItem> itemsOf(String categoryId) => [
    for (final i in _data.items)
      if (i.categoryId == categoryId) i,
  ];

  /// Búsqueda por nombre o descripción (insensible a mayúsculas).
  List<MenuItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return [
      for (final i in _data.items)
        if (i.name.toLowerCase().contains(q) ||
            i.description.toLowerCase().contains(q))
          i,
    ];
  }
}
