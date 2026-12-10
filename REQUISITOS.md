# Requisitos para instalar Yape Tracker

> Atajos (Windows): **INICIAR.bat** = ver la app en Chrome · **CREAR_APK.bat** = generar el APK.
> Lista corta de lo necesario en `requirements.txt`.

## Para verla en Chrome (lo mínimo)

| Requisito                       | Detalle                                                                               |
| ------------------------------- | ------------------------------------------------------------------------------------- |
| Flutter SDK (stable)            | 3.24 o superior. https://docs.flutter.dev/get-started/install                         |
| Google Chrome                   | Para `flutter run -d chrome` (modo demo)                                              |
| Windows: **Modo desarrollador** | Ajustes → Privacidad y seguridad → Para programadores. Flutter lo exige para plugins. |

Comprueba con `flutter doctor -v`.

## Para el APK / teléfono

| Requisito      | Detalle                                                                   |
| -------------- | ------------------------------------------------------------------------- |
| Android Studio | Instala el SDK de Android                                                 |
| JDK 21         | Viene con Android Studio reciente (el AGP 9 no compila el APK con JDK 17) |
| Licencias      | `flutter doctor --android-licenses`                                       |

## Generar el APK

- **Windows:** doble clic en `CREAR_APK.bat` → queda en `dist\yape_tracker.apk`.
- **Mac/Linux:** `bash scripts/build_apk.sh`.
- **GitHub (sin instalar nada):** cada `push` genera el APK. Entra a _Actions → última ejecución → Artifacts → yape-tracker-apk_.
  Si subes un tag (`git tag v0.4.0 && git push --tags`), el APK también queda en **Releases**.
- Si la build falla, `build_apk.log` (local) o el artefacto `build-log` (GitHub) tienen el motivo: pásamelo.

## Qué instala `scripts/setup` por ti

Genera `android/`, sube `minSdk` a 23 (OCR), copia el código nativo (`native/android/`: lector de notificaciones, receptor de «Compartir» y reglas R8 para ML Kit) y corre `flutter pub get` y los tests.

## En el teléfono

- **Pagos automáticos:** Ajustes → «Activar acceso a notificaciones». En Android 13+ con APK instalado a mano, primero Info de la app → ⋮ → «Permitir ajustes restringidos».
- **Compartir:** en WhatsApp o la galería, abre la captura → Compartir → Yape Tracker.

## Subir a GitHub

```bash
git init
git add .
git commit -m "Yape Tracker v0.4.0"
git branch -M main
git remote add origin https://github.com/BrotherMoreno/yape-tracker.git
git push -u origin main
```

## Notas

- En Chrome es un **modo demo** (datos de ejemplo, sin OCR ni Excel). Todo funciona en Android.
- El zip no trae binarios compilados.
