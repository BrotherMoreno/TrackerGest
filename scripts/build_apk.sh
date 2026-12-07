#!/usr/bin/env bash
# Genera el APK en dist/yape_tracker.apk :  bash scripts/build_apk.sh
cd "$(dirname "$0")/.."
bash scripts/setup.sh || true
flutter build apk --release 2>&1 | tee build_apk.log
APK=build/app/outputs/flutter-apk/app-release.apk
if [ ! -f "$APK" ]; then echo "La build fallo. Pasame build_apk.log"; exit 1; fi
mkdir -p dist && cp "$APK" dist/yape_tracker.apk && echo "APK listo: dist/yape_tracker.apk"
