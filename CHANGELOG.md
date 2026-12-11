# Changelog

## v0.7.1 — Pantalla de carga «Billete»
- Nueva pantalla de carga **Billete**: el billete del logo se dibuja y se arma solo (borde, esquinas, círculo, las 3 barras que suben y un brillo final). Se elige en Ajustes → Pantalla de carga.

## v0.7.0 — Rediseño: Negocios, Pagos, barra flotante y pantallas de carga a elegir
### Arreglado
- **Lista cortada abajo**: el último pago quedaba tapado por la barra y no se podía subir. Todas las pantallas ahora dejan espacio al final.

### Rediseño
- **Barra de pestañas flotante** con efecto cristal (blur), borde fino y sombra suave; la pestaña activa se resalta con una pastilla y un pequeño rebote. Se esconde sola cuando sale el teclado.
- **Pagos**: botón «Nuevo» en pastilla, buscador, **chips por negocio** (Todos, cada negocio, Sin negocio), pagos **agrupados por día** («HOY · 10 DIC 2026», «AYER…») con el total del día, filas con icono de color, hora y negocio, y los enviados en naranja con monto en rojo. Se mantiene deslizar para borrar.
- **Negocios**: tarjeta de resumen del mes con «+ Nuevo», tarjetas por negocio con icono de color, pagos del mes, monto, porcentaje y **barra de progreso animada**, tarjeta «Sin negocio» (al tocarla abre Pagos filtrado) y nota informativa.
- Resumen y Ajustes con el mismo encabezado, fondo lavanda, tarjetas con sombra suave y montos con cifras alineadas.
- Las pestañas animan su entrada la primera vez que se abren.

### Añadido
- **4 pantallas de carga a elegir** (Ajustes → Apariencia → Pantalla de carga): Clásico, Barras, Pulso y Saludo («Buenos días» + lo que recibiste hoy). Al tocar una se elige y se ve la vista previa. Se recuerda la elegida.

### Pendiente de verificar
- No se compiló ni probó en un teléfono: revisa el diseño en tamaños de pantalla pequeños y con texto grande.

### Próxima entrega (v0.8)
- Copia de seguridad / restaurar datos y pagos por revisar.

## v0.6.0 — Lectura correcta de capturas, diagramas y animaciones
### Arreglado (probado con tus capturas reales)
- **Monto en 0**: el OCR leía `s/ 20` en minúscula y la app solo aceptaba `S/`. Ahora reconoce mayúscula/minúscula, `S/20` y `S/.`.
- **Hora del celular en vez de la del pago**: se tomaba el primer `hh:mm` del texto (el reloj del teléfono, `21:40`). Ahora usa la hora del pago (la que lleva «a. m.»/«p. m.» o va pegada a la fecha): `04 dic. 2026 07:48 a. m.` → 04/12/2026 07:48.
- **Nombre `:`**: ahora toma el nombre que está bajo el monto («BNAC - Rebeca Moreno» → «Rebeca Moreno») e ignora textos de la interfaz de Yape.
- **N.º de operación**: se detecta aunque el OCR lo deje lejos de su etiqueta (`13263`).
- La misma captura importada dos veces ya no se duplica aunque no se haya leído el n.º de operación.
- Tests con el texto real del OCR.

### Añadido
- **Resumen con diagramas**: barras de lo recibido (7 días / Mes / Año, toca una barra para ver su monto) y dona por negocio con leyenda y porcentajes.
- **Animaciones**: barras y dona que crecen, montos que «cuentan» hasta su valor, secciones y filas que entran con fundido, y pantalla de carga animada.
- **Pantalla de carga** al iniciar: logo, nombre y barra de progreso, con fundido hacia la app.

### Pendiente de verificar
- No se compiló ni probó en un teléfono. La lógica del lector sí se probó con el texto real de tus capturas.

### Próxima entrega (v0.7)
- Copia de seguridad / restaurar datos y pagos por revisar.

## v0.5.0 — TrackerGest: nuevo nombre, logo y importación más segura
### Añadido
- **Nombre TrackerGest** en la app, el teléfono (ícono y menú «Compartir»), las pantallas y la versión web.
- **Logo** como ícono de la app (adaptativo en Android, con versión para íconos redondos/cuadrados), ícono de la web, pantalla de carga y Ajustes → Acerca de. `scripts/apply_native` copia los íconos y pone el nombre en `AndroidManifest.xml`.
- La pantalla de edición de un pago muestra el **texto que leyó el OCR**, para ver qué entendió la app.

### Arreglado (importar capturas)
- Si el OCR fallaba, la captura **se perdía sin avisar**. Ahora siempre queda registrada con su imagen como «Sin leer» (monto 0) para completarla a mano.
- El aviso de importación explica qué pasó: agregadas, sin monto leído, repetidas (mismo n.º de operación) y el **detalle técnico** del primer error.
- Reglas R8 más completas para que ML Kit no se recorte en la build release.

### Próxima entrega (v0.6)
- Copia de seguridad / restaurar datos y pagos por revisar.

## v0.4.3 — Build del APK: JDK 21
- **Arreglado**: la build fallaba en `:image_picker_android:lintVitalAnalyzeRelease` con `NoSuchMethodError: java.util.List.removeLast()`. El lint del Android Gradle Plugin 9 usa APIs de **Java 21** y el workflow compilaba con Java 17. Ahora usa JDK 21.
- Requisitos actualizados: JDK 21.

## v0.4.2 — La build ya no «pasa en verde» sin APK
- **Arreglado (CI)**: el paso de build usaba `| tee` sin `pipefail`, así que la ejecución salía en verde aunque `flutter build apk` fallara y no hubiera APK. Ahora el paso falla de verdad.
- Si la build falla, el error se muestra en la página **Summary** (sección *Annotations* y resumen del job) sin tener que descargar el log.
- La subida del APK exige que el archivo exista.

## v0.4.1 — Arreglo de la build del APK
- **Arreglado**: la build fallaba en `build.gradle.kts` con «`getDefaultProguardFile('proguard-android.txt')` is no longer supported». Con el Android Gradle Plugin 9 hay que usar `proguard-android-optimize.txt`. `apply_native` ahora escribe la línea correcta y además corrige proyectos donde ya se había aplicado la vieja.
- GitHub Actions: `actions/checkout@v5` y `actions/setup-java@v5` (se quitan los avisos de versiones obsoletas).

## v0.4.0 — Compartir desde WhatsApp y APK arreglado
### Añadido
- **Compartir → Yape Tracker**: desde WhatsApp o la galería, abre una o varias capturas y compártelas. La app abre, pregunta a qué negocio pertenecen (si tienes más de uno), las lee con OCR y las guarda. Funciona con la app cerrada (`ShareReceiverActivity.java`).
- Ajustes → *Compartir capturas* con la explicación de uso.
- `CREAR_APK.bat` y `scripts/build_apk.ps1|.sh`: generan `dist/yape_tracker.apk` y guardan `build_apk.log`.

### Arreglado
- **APK release**: se añaden reglas R8 (`proguard-rules.pro`) para ML Kit — error conocido «Missing classes detected» que corta la build release — y se referencian en `build.gradle`. `apply_native` lo hace solo.
- GitHub Actions ahora corre en **cualquier rama** (antes solo `main`), usa JDK 17, no se detiene por los tests y sube el **log** de la build como artefacto (`build-log`) aunque falle.
- Con un tag `v*` el APK se adjunta a **Releases**.

### Quitado
- Build y publicación de la **web en GitHub Pages** (workflow y `scripts/build_web`). El modo demo en Chrome sigue disponible en local con `INICIAR.bat`.

### Pendiente de verificar
- No se compiló ni probó en un teléfono. Si el APK vuelve a fallar, el log dice por qué.

### Próxima entrega (v0.5)
- Copia de seguridad / restaurar datos y pagos por revisar. (Dime si prefieres otra prioridad.)

## v0.3.0 — Pagos automáticos por notificación de Yape
### Añadido
- **Lector de notificaciones (Android)**: un servicio nativo (`native/android/YapeNotificationService.java`) guarda en cola las notificaciones de la app Yape. Sirve aunque Yape Tracker esté cerrado; los pagos se registran al abrirla o cada 10 s si ya está abierta.
- Los pagos detectados sacan **nombre y monto** del texto de la notificación y se guardan con la hora real de llegada.
- **Negocio por defecto** para pagos automáticos (Ajustes). Con un solo negocio se usa ese.
- Anti-duplicados para notificaciones repetidas (mismo nombre y monto en menos de 3 minutos).
- Ajustes → **Pagos automáticos**: última conexión del servicio, botón para activar el acceso a notificaciones, contador de detectados y **«Simular notificación»** (sirve para probar el flujo también en Chrome).
- `scripts/apply_native.ps1` / `.sh`: copian el servicio a `android/` y lo registran en `AndroidManifest.xml`. `setup` y GitHub Actions lo llaman solos.
- Test del parser con texto de notificación.

### Privacidad
- Solo se leen notificaciones del paquete de Yape (`com.bcp.innovacxion.yapeapp`). Todo queda en el teléfono.

### Dependencias nuevas
- `shared_preferences`, `android_intent_plus`.

### Pendiente de verificar
- No se compiló ni probó en un teléfono. El texto real de las notificaciones de Yape puede variar: si algún pago no se detecta, copia el texto exacto y se ajusta el parser.

### Próxima entrega (v0.4)
- Recibir capturas con **Compartir → Yape Tracker** desde WhatsApp.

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
