#!/usr/bin/env bash
# Arranque rapido en macOS/Linux:  bash iniciar.sh
cd "$(dirname "$0")"
command -v flutter >/dev/null || { echo "Flutter no esta instalado. Lee requirements.txt"; exit 1; }
[ -d web ] || flutter create --platforms=web --project-name yape_tracker .
rm -f test/widget_test.dart
flutter pub get && flutter run -d chrome
