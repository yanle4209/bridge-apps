# XpressMenu

XpressMenu — tu carta de precios en el celular: creala, compartela en PDF y
funciona sin internet.

## Funcionalidad

- Categorías y platos con precio, descripción, etiqueta de la casa
  ("Recomendado", "Picante"…) y foto desde la galería.
- Alérgenos: los 14 de la lista UE, en español e inglés.
- Estado "Agotado" por plato y búsqueda por nombre o descripción.
- Reorden de categorías manteniendo presionado.
- Ajustes del negocio: nombre, moneda (RD$, $, €), descripciones visibles y
  pie de carta (horario, "precios con ITBIS", dirección…).
- Logo propio para la cabecera de la carta y del PDF.
- Carta en PDF A4 con categorías, precios y alérgenos, compartida con la
  hoja del sistema (`printing`).
- Ajustes de tema (sistema/claro/oscuro) e idioma (español/inglés),
  persistentes.

## Desarrollo

```sh
/home/yanlerod/flutter/bin/flutter pub get
/home/yanlerod/flutter/bin/flutter analyze
/home/yanlerod/flutter/bin/flutter test
/home/yanlerod/flutter/bin/flutter run
```

## Estructura

- `lib/core/storage/` — `MenuStore` (carta completa en un JSON de
  `shared_preferences`), logo, ajustes.
- `lib/core/pdf/menu_pdf.dart` — generación de la carta en PDF.
- `lib/core/theme/` — paleta BuscandoAndo y tema claro/oscuro.
- `lib/features/menu/` — la carta, el editor de platos y categorías.
- `lib/features/settings/` — ajustes del negocio y exportación.
- `lib/l10n/app_strings.dart` — textos en español e inglés.
