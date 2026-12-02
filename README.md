# bridge-apps

Fábrica de apps Android offline-first hechas con Flutter y Material 3.

## Contenido

- `app_template/` — plantilla base compartida (tema, i18n es/en, ajustes,
  dependencias de PDF/impresión/compartir y pruebas de humo).
- `new_app.sh` — genera una app nueva desde la plantilla sin dejar restos del
  nombre anterior.
- `factura_rapida/` — primera app: facturas en PDF, con impuesto configurable,
  borrador autoguardado y ajustes de tema e idioma.

## Requisitos

- Flutter 3.50+ (Dart 3.14+). En esta máquina está en `/home/yanlerod/flutter`;
  el ejecutable es `/home/yanlerod/flutter/bin/flutter`.
- Android Studio en `/home/yanlerod/android-studio` (comando `studio`).
- Android SDK en `/home/yanlerod/Android/Sdk` (Android 36 + build-tools 36.0.0).

## Uso

```sh
./new_app.sh mi_app --display "Mi App" --package com.yanle.mi_app
cd mi_app
/home/yanlerod/flutter/bin/flutter run
```

Ver `AGENTS.md` para las reglas de trabajo del workspace.
