# Changelog

## v0.2.5 — Arranque rápido
- Carpeta `web/` ya incluida: ya no hace falta `flutter create` para ver la app en Chrome.
- `INICIAR.bat` / `iniciar.sh`: comprueban Flutter, instalan paquetes (`flutter pub get`) y abren Chrome con un clic.
- `requirements.txt`: lista de herramientas y paquetes necesarios (los paquetes reales se instalan desde `pubspec.yaml`).
- `.vscode/launch.json`: F5 abre la app directo en Chrome.

## v0.2.4 — Arreglo de compilación
- `home_shell.dart`: se usaba `SelectableText` (solo existe en Material) y la app no compilaba en Chrome. Ahora usa `Text`.

## v0.2.3 — Paquete listo para instalar y subir a GitHub
- `REQUISITOS.md` con lo necesario para instalar (Flutter, Chrome, Android, Modo desarrollador en Windows) y los pasos para GitHub.
- Scripts `scripts/setup`, `run_web` y `build_web` (Windows y macOS/Linux): generan `android/` y `web/`, ajustan `minSdk` para el OCR, instalan dependencias y corren tests.
- GitHub Actions (`.github/workflows/build.yml`): tests, publicación web en GitHub Pages y APK como artefacto descargable.
- Los scripts borran el test de ejemplo que crea `flutter create` para que `flutter test` pase.

## v0.2.2 — Errores visibles al iniciar
- Si la carga inicial falla, la app muestra el error en pantalla (antes quedaba en blanco).

## v0.2.1 — Modo demo en Chrome

### Añadido
- **Modo demo web**: `flutter run -d chrome` muestra la interfaz real con 2 negocios y 6 pagos de ejemplo guardados en memoria (se reinician al recargar).
- En web, «Importar capturas» crea un pago de ejemplo (no hay OCR en el navegador).

### Limitaciones del modo web
- Sin OCR, sin base de datos persistente y sin exportar a Excel (muestra un aviso). Todo eso sigue funcionando en Android.

## v0.2.0 — Negocios, Excel y diseño iOS

### Añadido
- **Negocios**: crea, edita (nombre y color) y borra los negocios que quieras. Cada captura se asigna a un negocio al importarla; se puede cambiar después al editar el pago.
- **Exportar a Excel (.xlsx)**: todos los negocios o uno solo. Incluye hoja `Resumen` (pagos y total por negocio), una hoja por negocio con su total recibido y una hoja `Todos`. Se comparte/guarda con la hoja de compartir del teléfono.
- **Menú de navegación** con barra de pestañas inferior: Resumen · Pagos · Negocios · Ajustes.
- **Resumen**: totales hoy / mes / general, desglose por negocio y últimos pagos.
- **Pagos**: filtro por negocio, búsqueda por nombre, borrado deslizando con confirmación.
- Ajustes: exportar a Excel, copiar CSV (ahora con columna `negocio`), versión.

### Cambiado
- **Rediseño estilo Apple (guías iOS)**: widgets Cupertino, títulos grandes, listas agrupadas, hojas modales con Cancelar/Guardar, hojas de acción para elegir y confirmar, colores del sistema con modo oscuro, tamaños de texto dinámicos y áreas táctiles de 44 pt.
- Base de datos **v2**: tabla `businesses` y columna `business_id`. Si vienes de la v0.1.0, tus pagos pasan solos a un negocio llamado «Mi negocio».
- Al borrar un negocio, sus pagos **no se borran**: quedan como «Sin negocio».
- Las capturas repetidas (misma operación) ahora también borran la copia de imagen que sobraba.

### Dependencias nuevas
- `excel` (generar .xlsx), `share_plus` (compartir el archivo), `cupertino_icons`.

### Pendiente de verificar
- No se compiló ni se probó en emulador/dispositivo en esta entrega. Revisar: tamaños iPhone SE / Pro Max equivalentes, modo claro/oscuro y texto grande.

### Próxima entrega (v0.3)
- Lector de **notificaciones de Yape** (Android `NotificationListenerService`) para registrar pagos y nombres automáticamente y asignarlos a un negocio.
- Recibir capturas con **Compartir → Yape Tracker** desde WhatsApp.

## v0.1.0 — Base: capturas + OCR + seguimiento
- Importar varias capturas, OCR en el teléfono (ML Kit), SQLite con anti-duplicados por operación, totales hoy/mes/total, edición, búsqueda, CSV, tests del parser.
