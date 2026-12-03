# Requisitos para instalar Yape Tracker

> Atajo: doble clic en `INICIAR.bat` (Windows) o `bash iniciar.sh`. Lista corta en `requirements.txt`.

## Para verla en Chrome (lo mínimo)
| Requisito | Detalle |
|---|---|
| Flutter SDK (canal stable) | 3.24 o superior (incluye Dart 3.3+). https://docs.flutter.dev/get-started/install |
| Google Chrome | Para `flutter run -d chrome` |
| Git | Para Flutter y para subir a GitHub |
| Windows: **Modo desarrollador** | Ajustes → Privacidad y seguridad → Para programadores → activar. Flutter lo exige para plugins (symlinks). |

Comprueba todo con `flutter doctor -v`.

## Para el teléfono Android (APK / USB)
| Requisito | Detalle |
|---|---|
| Android Studio | Instala el SDK de Android y las herramientas de línea de comandos |
| JDK 17 | Viene con Android Studio |
| Licencias | `flutter doctor --android-licenses` (aceptar todo) |
| Teléfono | Opciones de desarrollador → Depuración USB, cable de datos |

## Instalación (una sola vez)
```powershell
# Windows
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
```
```bash
# macOS / Linux
bash scripts/setup.sh
```
El script genera las carpetas `android/` y `web/`, ajusta `minSdk` para el OCR, instala dependencias y corre los tests.

## Usar
- Chrome (modo demo con datos de ejemplo): `scripts\run_web.ps1` o `flutter run -d chrome`
- Teléfono: `flutter run`
- APK: `flutter build apk --release`
- Build web para GitHub Pages: `scripts\build_web.ps1 -Repo yape-tracker` (crea la carpeta `docs/`)

## Subir a GitHub
```bash
git init
git add .
git commit -m "Yape Tracker v0.2.3"
git branch -M main
git remote add origin https://github.com/BrotherMoreno/yape-tracker.git
git push -u origin main
```
1. En GitHub: **Settings → Pages → Source: GitHub Actions**.
2. Cada `push` a `main` ejecuta `.github/workflows/build.yml`: corre los tests, publica la **web** en GitHub Pages y deja el **APK** descargable en *Actions → la ejecución → Artifacts → yape-tracker-apk*.
3. La web quedará en `https://BrotherMoreno.github.io/yape-tracker/`.

## Notas
- En web es un **modo demo** (datos de ejemplo en memoria, sin OCR ni Excel). Todo funciona en Android.
- El zip no trae binarios compilados: la build se genera con los scripts o con GitHub Actions.
