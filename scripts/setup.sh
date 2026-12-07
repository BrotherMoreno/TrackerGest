#!/usr/bin/env bash
# Instalación en macOS / Linux:  bash scripts/setup.sh
set -e
cd "$(dirname "$0")/.."
command -v flutter >/dev/null || { echo "Flutter no está instalado. Lee REQUISITOS.md"; exit 1; }
if [ ! -d android ] || [ ! -d web ]; then
  flutter create --platforms=android,web --project-name yape_tracker .
fi
rm -f test/widget_test.dart
sed -i.bak -E 's/minSdk(Version)?[[:space:]]*=?[[:space:]]*flutter\.minSdkVersion/minSdk = 23/' android/app/build.gradle* 2>/dev/null || true
rm -f android/app/*.bak
bash scripts/apply_native.sh
flutter pub get
flutter test
echo "Listo. Chrome: flutter run -d chrome   |   Teléfono: flutter run"
