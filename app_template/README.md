# app_template

Plantilla base para apps Android offline-first hechas con Flutter y Material 3.

## Qué incluye

- Tema claro/oscuro generado desde un color semilla (`lib/core/theme/app_theme.dart`).
- Ajustes persistentes con `shared_preferences` (`lib/core/storage/settings_store.dart`):
  tema, idioma y color semilla.
- i18n propio español/inglés (`lib/l10n/app_strings.dart`), sin generador de código.
- Dependencias listas para PDF, impresión, compartir y archivos:
  `pdf`, `printing`, `share_plus`, `path_provider`, `intl`.
- Pruebas de humo en `test/app_smoke_test.dart`.

## Crear una app nueva

No copies esta carpeta a mano. Desde la raíz del workspace:

```sh
./new_app.sh mi_app --display "Mi App" --package com.yanle.mi_app
```

El script renombra paquete, `applicationId`, `namespace`, `MainActivity.kt`, label de
Android, README, descripción del `pubspec.yaml` y los imports `package:app_template/`,
elimina restos de IDE y ejecuta `flutter pub get`.

Opciones: `--color 0xFFRRGGBB`, `--variant core|monetized`, `--target <dir>`, `--force`.

## Comandos

```sh
/home/yanlerod/flutter/bin/flutter pub get
/home/yanlerod/flutter/bin/flutter analyze
/home/yanlerod/flutter/bin/flutter test
/home/yanlerod/flutter/bin/flutter build apk --release
```
