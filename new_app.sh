#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $0 <project_name> [options]
  --package <com.example.app>   Application ID / namespace (default: com.yanle.<project_name>)
  --display <"Display Name">    Human readable app name (default: project_name)
  --color <0xFFRRGGBB>          Seed color hex (default: 0xFF2563EB)
  --variant <core|monetized>     core (no billing/ads) or monetized (default: core)
  --target <dir>                Destination directory (default: <script_dir>/<project_name>)
EOF
}

if [[ $# -lt 1 ]]; then usage; exit 1; fi

PROJECT="$1"; shift
PACKAGE=""
DISPLAY=""
COLOR="0xFF2563EB"
VARIANT="core"
TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package) PACKAGE="$2"; shift 2;;
    --display) DISPLAY="$2"; shift 2;;
    --color) COLOR="$2"; shift 2;;
    --variant) VARIANT="$2"; shift 2;;
    --target) TARGET="$2"; shift 2;;
    *) echo "Unknown option: $1"; usage; exit 1;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/app_template"

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "Template not found: $TEMPLATE_DIR"; exit 1
fi

if [[ -z "$PACKAGE" ]]; then PACKAGE="com.yanle.${PROJECT}"; fi
if [[ -z "$DISPLAY" ]]; then DISPLAY="$PROJECT"; fi
if [[ -z "$TARGET" ]]; then TARGET="$SCRIPT_DIR/$PROJECT"; fi

if [[ -e "$TARGET" ]]; then
  echo "Destination already exists: $TARGET"; exit 1
fi

cp -r "$TEMPLATE_DIR" "$TARGET"

# pubspec name
sed -i "s/^name: app_template/name: $PROJECT/" "$TARGET/pubspec.yaml"

# Android namespace / applicationId
sed -i "s/namespace = \"com.yanle.app_template\"/namespace = \"$PACKAGE\"/" "$TARGET/android/app/build.gradle.kts"
sed -i "s/applicationId = \"com.yanle.app_template\"/applicationId = \"$PACKAGE\"/" "$TARGET/android/app/build.gradle.kts"

# AndroidManifest label
sed -i "s/android:label=\"app_template\"/android:label=\"$DISPLAY\"/" "$TARGET/android/app/src/main/AndroidManifest.xml"

# MainActivity package
OLD_PKG="com.yanle.app_template"
NEW_PKG="$PACKAGE"
OLD_PATH="${OLD_PKG//.//}"
NEW_PATH="${NEW_PKG//.//}"
mkdir -p "$TARGET/android/app/src/main/kotlin/$NEW_PATH"
cat > "$TARGET/android/app/src/main/kotlin/$NEW_PATH/MainActivity.kt" <<EOF
package $NEW_PKG

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
EOF
rm -rf "$TARGET/android/app/src/main/kotlin/$OLD_PATH"

# SettingsStore appName and seed color
python3 - "$TARGET/lib/core/storage/settings_store.dart" "$DISPLAY" "$COLOR" <<'PY'
import re, sys
p, display, color = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(p).read()
s = s.replace("  String get appName => 'App Template';", f"  String get appName => '{display}';")
s = s.replace("  Color get seedColor => Color(_prefs.getInt(_keySeed) ?? 0xFF2563EB);",
              f"  Color get seedColor => Color(_prefs.getInt(_keySeed) ?? {color});")
open(p, 'w').write(s)
PY

# Variant handling: core keeps as-is; monetized is a placeholder note.
if [[ "$VARIANT" == "monetized" ]]; then
  echo "Variant 'monetized' selected: remember to add in_app_purchase and google_mobile_ads to pubspec and wire them up." >&2
fi

# Remove template build artifacts copied by mistake
rm -rf "$TARGET/build" "$TARGET/.dart_tool" "$TARGET/android/.gradle" "$TARGET/android/local.properties"

echo "Created project: $TARGET"
echo "Package: $PACKAGE"
echo "Display: $DISPLAY"
echo "Variant: $VARIANT"