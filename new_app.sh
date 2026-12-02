#!/usr/bin/env bash
#
# Genera una app nueva a partir de app_template/ sin dejar restos de la plantilla.
#
set -euo pipefail

usage() {
  cat <<EOF
Uso: $0 <nombre_proyecto> [opciones]

  --package <com.example.app>   ID de aplicación / namespace (por defecto: com.yanle.<nombre>)
  --display <"Nombre Visible">  Nombre visible de la app (por defecto: nombre humanizado)
  --color <0xFFRRGGBB>          Color semilla (por defecto: 0xFF2563EB)
  --variant <core|monetized>    core = sin monetización; monetized agrega billing + ads (por defecto: core)
  --target <dir>                Directorio destino (por defecto: <dir del script>/<nombre>)
  --force                       Sobrescribe el destino si ya existe
  --skip-pub-get                No ejecutar 'flutter pub get' al final

Ejemplo:
  $0 mi_app --display "Mi App" --package com.yanle.mi_app --color 0xFF0EA5E9
EOF
}

die() { echo "Error: $*" >&2; exit 1; }

[[ $# -ge 1 ]] || { usage; exit 1; }

PROJECT="$1"
shift

PACKAGE=""
DISPLAY=""
COLOR="0xFF2563EB"
VARIANT="core"
TARGET=""
FORCE=0
SKIP_PUB_GET=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package)      PACKAGE="${2:-}"; shift 2 ;;
    --display)      DISPLAY="${2:-}"; shift 2 ;;
    --color)        COLOR="${2:-}"; shift 2 ;;
    --variant)      VARIANT="${2:-}"; shift 2 ;;
    --target)       TARGET="${2:-}"; shift 2 ;;
    --force)        FORCE=1; shift ;;
    --skip-pub-get) SKIP_PUB_GET=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *)              die "opción desconocida: $1" ;;
  esac
done

# ---------------------------------------------------------------- validaciones
[[ "$PROJECT" =~ ^[a-z][a-z0-9_]*$ ]] \
  || die "nombre de proyecto inválido: '$PROJECT' (usa minúsculas, números y '_' y empieza con letra)"

[[ -z "$PACKAGE" ]] && PACKAGE="com.yanle.${PROJECT}"
[[ "$PACKAGE" =~ ^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$ ]] \
  || die "package inválido: '$PACKAGE' (formato esperado: com.empresa.app)"

[[ "$COLOR" =~ ^0x[Ff][Ff][0-9A-Fa-f]{6}$ ]] \
  || die "color inválido: '$COLOR' (formato esperado: 0xFFRRGGBB)"

[[ "$VARIANT" == "core" || "$VARIANT" == "monetized" ]] \
  || die "variant inválido: '$VARIANT' (usa core o monetized)"

humanize() {
  local text="${1//_/ }" word out=()
  for word in $text; do
    out+=("${word^}")
  done
  printf '%s' "${out[*]}"
}

[[ -z "$DISPLAY" ]] && DISPLAY="$(humanize "$PROJECT")"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/app_template"
[[ -d "$TEMPLATE_DIR/lib" ]] || die "plantilla no encontrada en: $TEMPLATE_DIR"

[[ -z "$TARGET" ]] && TARGET="$SCRIPT_DIR/$PROJECT"
TARGET="$(cd "$(dirname "$TARGET")" && pwd)/$(basename "$TARGET")"

if [[ -e "$TARGET" ]]; then
  if [[ "$FORCE" -eq 1 ]]; then
    echo "Aviso: --force, se borra el destino existente: $TARGET"
    rm -rf "$TARGET"
  else
    die "el destino ya existe: $TARGET (usa --force para reemplazarlo)"
  fi
fi

# --------------------------------------------------------------------- copiar
mkdir -p "$TARGET"
(
  cd "$TEMPLATE_DIR"
  tar \
    --exclude='./build' \
    --exclude='./.dart_tool' \
    --exclude='./.idea' \
    --exclude='*.iml' \
    --exclude='./.flutter-plugins-dependencies' \
    --exclude='./android/.gradle' \
    --exclude='./android/.kotlin' \
    --exclude='./android/local.properties' \
    -cf - .
) | (
  cd "$TARGET"
  tar -xf -
)

# ---------------------------------------------------------------- reemplazos
python3 - "$TARGET" "$PROJECT" "$PACKAGE" "$DISPLAY" "$COLOR" <<'PY'
import html
import os
import re
import shutil
import sys

target, project, package, display, color = sys.argv[1:6]
OLD_PKG = "com.yanle.app_template"
old_display = "App Template"

def read(path):
    with open(path, "r", encoding="utf-8") as f:
        return f.read()

def write(path, content):
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)

def replace_in(path, pairs):
    if not os.path.exists(path):
        return
    content = read(path)
    for old, new in pairs:
        content = content.replace(old, new)
    write(path, content)

# pubspec: nombre y descripción
pubspec = os.path.join(target, "pubspec.yaml")
content = read(pubspec)
lines = content.splitlines()
for i, line in enumerate(lines):
    if line.startswith("name:"):
        lines[i] = f"name: {project}"
        break
for i, line in enumerate(lines):
    if line.startswith("description:"):
        lines[i] = f'description: "{display} — app Android offline-first."'
        break
write(pubspec, "\n".join(lines) + "\n")

# Android: namespace y applicationId
replace_in(
    os.path.join(target, "android/app/build.gradle.kts"),
    [(OLD_PKG, package)],
)

# Android: label visible (escapando &, <, > y comillas)
manifest = os.path.join(target, "android/app/src/main/AndroidManifest.xml")
content = read(manifest)
content = re.sub(
    r'android:label="[^"]*"',
    f'android:label="{html.escape(display, quote=True)}"',
    content,
    count=1,
)
write(manifest, content)

# SettingsStore: nombre de la app y color semilla
dart_display = display.replace("\\", "\\\\").replace("'", "\\'")
replace_in(
    os.path.join(target, "lib/core/storage/settings_store.dart"),
    [
        (f"String get appName => '{old_display}';", f"String get appName => '{dart_display}';"),
        ("0xFF2563EB", color),
    ],
)

# AppStrings: título de la app
replace_in(
    os.path.join(target, "lib/l10n/app_strings.dart"),
    [("String get appTitle => isEs ? 'Plantilla' : 'Template';",
      f"String get appTitle => '{dart_display}';")],
)

# Imports internos del paquete
for root, _dirs, files in os.walk(target):
    if "/build" in root or "/.dart_tool" in root:
        continue
    for name in files:
        if not name.endswith(".dart"):
            continue
        path = os.path.join(root, name)
        replace_in(path, [("package:app_template/", f"package:{project}/")])

# MainActivity: paquete y ruta
old_path = os.path.join(target, "android/app/src/main/kotlin", *OLD_PKG.split("."))
new_path = os.path.join(target, "android/app/src/main/kotlin", *package.split("."))
os.makedirs(new_path, exist_ok=True)
write(
    os.path.join(new_path, "MainActivity.kt"),
    f"""package {package}

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
""",
)
if os.path.isdir(old_path) and os.path.abspath(old_path) != os.path.abspath(new_path):
    shutil.rmtree(old_path)

# README
write(
    os.path.join(target, "README.md"),
    f"""# {project}

{display} — app Android offline-first generada desde `app_template`.

## Desarrollo

```sh
/home/yanlerod/flutter/bin/flutter pub get
/home/yanlerod/flutter/bin/flutter analyze
/home/yanlerod/flutter/bin/flutter test
/home/yanlerod/flutter/bin/flutter run
```

- Paquete Dart: `{project}`
- Application ID: `{package}`
- Nombre visible: {display}
- Color semilla: `{color}`

## Estructura

- `lib/core/` — storage, tema, utilidades compartidas.
- `lib/features/` — pantallas por funcionalidad.
- `lib/l10n/app_strings.dart` — textos en español e inglés.
""",
)
PY

# Restos de IDE que pudieran venir de la plantilla
rm -rf "$TARGET/.idea"
find "$TARGET" -name "*.iml" -delete 2>/dev/null || true

# ------------------------------------------------------------------ flutter
FLUTTER_BIN="${FLUTTER_BIN:-}"
if [[ -z "$FLUTTER_BIN" ]]; then
  if command -v flutter >/dev/null 2>&1; then
    FLUTTER_BIN="$(command -v flutter)"
  elif [[ -x "/home/yanlerod/flutter/bin/flutter" ]]; then
    FLUTTER_BIN="/home/yanlerod/flutter/bin/flutter"
  fi
fi

if [[ "$VARIANT" == "monetized" ]]; then
  if [[ -z "$FLUTTER_BIN" ]]; then
    die "variant monetized requiere Flutter en el PATH; no se encontró el SDK"
  fi
  echo "Agregando dependencias de monetización..."
  ( cd "$TARGET" && "$FLUTTER_BIN" pub add in_app_purchase google_mobile_ads )
  echo "Aviso: variant monetized deja los plugins instalados; falta configurar productos,"
  echo "       IDs de anuncios y la UI de compra en lib/core/monetization/." >&2
fi

if [[ "$SKIP_PUB_GET" -eq 1 ]]; then
  echo "Aviso: --skip-pub-get, se omite la resolución de dependencias."
elif [[ -n "$FLUTTER_BIN" ]]; then
  echo "Resolviendo dependencias con $FLUTTER_BIN ..."
  ( cd "$TARGET" && "$FLUTTER_BIN" pub get )
else
  echo "Aviso: no se encontró Flutter; ejecuta 'flutter pub get' en $TARGET" >&2
  echo "       (SDK esperado en /home/yanlerod/flutter o en el PATH)" >&2
fi

echo
echo "Proyecto creado: $TARGET"
echo "  nombre:  $PROJECT"
echo "  paquete: $PACKAGE"
echo "  display: $DISPLAY"
echo "  color:   $COLOR"
echo "  variant: $VARIANT"
