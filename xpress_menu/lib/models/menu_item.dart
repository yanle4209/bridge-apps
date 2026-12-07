import 'dart:convert';

/// Categoría de la carta (entradas, platos fuertes, bebidas…).
class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory MenuCategory.fromJson(Map<String, dynamic> json) =>
      MenuCategory(id: json['id'] as String, name: json['name'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Plato o bebida de la carta.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    this.description = '',
    this.available = true,
    this.allergens = const [],
    this.note = '',
    this.imagePath,
  });

  final String id;
  final String categoryId;
  final String name;

  /// Precio en la moneda elegida (sin símbolo).
  final double price;

  /// Descripción corta; puede estar vacía.
  final String description;

  /// `false` se muestra como "Agotado" y no se destaca en la carta.
  final bool available;

  /// Ids de [AllergenCatalog] presentes en el plato.
  final List<String> allergens;

  /// Etiqueta de la casa: "Recomendado", "Picante", "Nuevo"…
  final String note;

  /// Ruta local de la foto (opcional), dentro del directorio de la app.
  final String? imagePath;

  MenuItem copyWith({
    String? categoryId,
    String? name,
    double? price,
    String? description,
    bool? available,
    List<String>? allergens,
    String? note,
    String? imagePath,
  }) {
    return MenuItem(
      id: id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      available: available ?? this.available,
      allergens: allergens ?? this.allergens,
      note: note ?? this.note,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
    id: json['id'] as String,
    categoryId: json['categoryId'] as String,
    name: json['name'] as String,
    price: (json['price'] as num).toDouble(),
    description: json['description'] as String? ?? '',
    available: json['available'] as bool? ?? true,
    allergens: (json['allergens'] as List?)?.cast<String>() ?? const [],
    note: json['note'] as String? ?? '',
    imagePath: json['imagePath'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'categoryId': categoryId,
    'name': name,
    'price': price,
    'description': description,
    'available': available,
    'allergens': allergens,
    'note': note,
    'imagePath': imagePath,
  };
}

/// Ajustes visibles de la carta (nombre del negocio y presentación).
class MenuConfig {
  const MenuConfig({
    this.businessName = '',
    this.currency = 'RD\$',
    this.showDescriptions = true,
    this.footer = '',
  });

  /// Nombre del negocio en la cabecera de la carta y del PDF.
  final String businessName;

  /// Símbolo monetario: `RD$`, `$`, `€`…
  final String currency;

  /// Mostrar la descripción de cada plato en la carta.
  final bool showDescriptions;

  /// Pie de carta (horario, "precios con ITBIS", dirección…).
  final String footer;

  MenuConfig copyWith({
    String? businessName,
    String? currency,
    bool? showDescriptions,
    String? footer,
  }) {
    return MenuConfig(
      businessName: businessName ?? this.businessName,
      currency: currency ?? this.currency,
      showDescriptions: showDescriptions ?? this.showDescriptions,
      footer: footer ?? this.footer,
    );
  }

  factory MenuConfig.fromJson(Map<String, dynamic> json) => MenuConfig(
    businessName: json['businessName'] as String? ?? '',
    currency: json['currency'] as String? ?? 'RD\$',
    showDescriptions: json['showDescriptions'] as bool? ?? true,
    footer: json['footer'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'businessName': businessName,
    'currency': currency,
    'showDescriptions': showDescriptions,
    'footer': footer,
  };
}

/// Catálogo fijo de alérgenos (lista UE de 14) con etiquetas es/en.
abstract final class AllergenCatalog {
  static const _all = <(String, String, String)>[
    ('gluten', 'Gluten', 'Gluten'),
    ('crustaceos', 'Crustáceos', 'Crustaceans'),
    ('huevo', 'Huevo', 'Eggs'),
    ('pescado', 'Pescado', 'Fish'),
    ('cacahuetes', 'Cacahuetes', 'Peanuts'),
    ('soja', 'Soja', 'Soybeans'),
    ('lacteos', 'Lácteos', 'Milk'),
    ('frutos_secos', 'Frutos secos', 'Tree nuts'),
    ('apio', 'Apio', 'Celery'),
    ('mostaza', 'Mostaza', 'Mustard'),
    ('sesamo', 'Sésamo', 'Sesame'),
    ('sulfitos', 'Sulfitos', 'Sulphites'),
    ('altramuces', 'Altramuces', 'Lupin'),
    ('moluscos', 'Moluscos', 'Molluscs'),
  ];

  static List<String> get ids => [for (final a in _all) a.$1];

  static String label(String id, {required bool isEs}) {
    for (final a in _all) {
      if (a.$1 == id) return isEs ? a.$2 : a.$3;
    }
    return id;
  }

  static bool isKnown(String id) => ids.contains(id);
}

/// Ids nuevos por inserción: micros + aleatorio, sin dependencias.
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${(DateTime.now().microsecondsSinceEpoch % 9973).toRadixString(36)}';

/// La carta completa: ajustes + categorías + platos, en un JSON.
class MenuData {
  const MenuData({
    this.config = const MenuConfig(),
    this.categories = const [],
    this.items = const [],
  });

  final MenuConfig config;
  final List<MenuCategory> categories;
  final List<MenuItem> items;

  MenuData copyWith({
    MenuConfig? config,
    List<MenuCategory>? categories,
    List<MenuItem>? items,
  }) {
    return MenuData(
      config: config ?? this.config,
      categories: categories ?? this.categories,
      items: items ?? this.items,
    );
  }

  factory MenuData.fromJson(Map<String, dynamic> json) => MenuData(
    config: MenuConfig.fromJson(
      (json['config'] as Map<String, dynamic>?) ?? const {},
    ),
    categories: (json['categories'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(MenuCategory.fromJson)
        .toList(),
    items: (json['items'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(MenuItem.fromJson)
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'config': config.toJson(),
    'categories': [for (final c in categories) c.toJson()],
    'items': [for (final i in items) i.toJson()],
  };

  String encode() => jsonEncode(toJson());

  factory MenuData.decode(String raw) =>
      MenuData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
