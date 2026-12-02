# Reglas del workspace `bridge-apps` (Flutter / Android)

Este directorio contiene apps Flutter offline-first para Android, generadas a partir de
`app_template/` con el script `new_app.sh`. Estas reglas tienen prioridad sobre el
`AGENTS.md` de la carpeta padre (que describe un proyecto Django distinto).

## Rutas reales

- Directorio de trabajo: `/home/yanlerod/Documents/Default Project/bridge-apps`
- Plantilla base: `app_template/`
- Generador de apps: `./new_app.sh`
- Flutter SDK: `/home/yanlerod/flutter` (usar `/home/yanlerod/flutter/bin/flutter` y
  `/home/yanlerod/flutter/bin/dart`; no asumir que está en el `PATH`)
- Android Studio: `/home/yanlerod/android-studio` (comando `studio` en `~/.local/bin`,
  también aparece en el menú de aplicaciones)
- Android SDK: `/home/yanlerod/Android/Sdk` (platform 36, build-tools 36.0.0,
  platform-tools ya instalados y licencias aceptadas)
- JDK usado por Gradle: `/home/yanlerod/android-studio/jbr` (configurado con
  `flutter config --jdk-dir`)

## Comandos

- Obtener dependencias: `/home/yanlerod/flutter/bin/flutter pub get`
- Análisis estático: `/home/yanlerod/flutter/bin/flutter analyze`
- Tests: `/home/yanlerod/flutter/bin/flutter test`
- Formato: `/home/yanlerod/flutter/bin/dart format lib test`
- Crear una app nueva: `./new_app.sh <nombre> --display "Nombre Visible" --package com.yanle.<nombre>`
- Build de APK: `/home/yanlerod/flutter/bin/flutter build apk --release`
- Abrir el IDE: `studio` (o `studio .` desde la carpeta del proyecto)
- Emulador: crear un AVD desde Android Studio (Device Manager); `adb` está en
  `/home/yanlerod/Android/Sdk/platform-tools/adb`

## Reglas de código

- `material_ui` reemplaza a `package:flutter/material.dart` en este workspace: importar
  siempre `package:material_ui/material_ui.dart`. No mezclar ambos imports.
- El SDK declarado en `pubspec.yaml` debe reflejar lo que exige `material_ui`
  (Dart >= 3.13, Flutter >= 3.47). Si se sube el lock, subir el `environment`.
- Textos visibles: van en `lib/l10n/app_strings.dart` (es/en). Nunca hardcodear texto
  en widgets ni en el PDF.
- Estado persistente: `lib/core/storage/` con `shared_preferences`. Nada de backend.
- Antes de terminar un cambio: `flutter analyze` limpio y `flutter test` en verde.
- Los artefactos (`build/`, `.dart_tool/`, `.idea/`, `*.iml`, `local.properties`) están
  en `.gitignore`: nunca se commitean ni se copian entre proyectos.

## Reglas del generador

- `new_app.sh` debe producir un proyecto sin restos de `app_template`: nombre de paquete,
  `applicationId`, `namespace`, `MainActivity.kt`, label de Android, `README.md`,
  `description` del `pubspec.yaml`, `.iml` y `.idea` si existen.
- Después de generar, el script ejecuta `flutter pub get`.
- No se borra ni se sobrescribe un directorio existente sin confirmación explícita.
