import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../models/business.dart';
import '../services/export_service.dart';
import '../services/notification_inbox.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'appearance_screen.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  Future<void> _exportExcel(BuildContext context) async {
    final s = AppScope.read(context);
    if (s.payments.isEmpty) {
      await showMessage(context, 'No hay pagos para exportar', 'Importa tus capturas primero.');
      return;
    }
    final pick = await chooseBusiness(context, s.businesses,
        includeAll: true, message: 'Se creará un archivo .xlsx para guardar o compartir.');
    if (pick == null || !context.mounted) return;
    final only = pick.id == allBusinesses.id ? null : pick;
    if (only != null && s.paymentsOf(only.id).isEmpty) {
      await showMessage(context, 'Sin pagos', '«${only.name}» aún no tiene pagos.');
      return;
    }
    try {
      await ExportService.exportExcel(payments: s.payments, businesses: s.businesses, only: only);
    } catch (e) {
      if (context.mounted) await showMessage(context, 'No se pudo exportar', '$e');
    }
  }

  Future<void> _copyCsv(BuildContext context) async {
    final s = AppScope.read(context);
    await Clipboard.setData(ClipboardData(text: ExportService.csv(s.payments, s.businesses)));
    if (context.mounted) await showMessage(context, 'CSV copiado', 'Pégalo en una nota o en una hoja de cálculo.');
  }

  Future<void> _pickAutoBusiness(BuildContext context) async {
    final s = AppScope.read(context);
    if (s.businesses.isEmpty) {
      await showMessage(context, 'Primero crea un negocio', 'Ve a la pestaña Negocios y toca +.');
      return;
    }
    final b = await chooseBusiness(context, s.businesses,
        message: 'Los pagos detectados por notificación se guardarán en este negocio.');
    if (b != null) await s.setAutoBusiness(b.id);
  }

  Future<void> _simulate(BuildContext context) async {
    final s = AppScope.read(context);
    final r = Random();
    const names = ['SOFIA QUISPE R.', 'PEDRO DIAZ L.', 'ROSA HUAMAN C.', 'LUIS VEGA M.'];
    final amount = 5 + r.nextInt(120);
    final added = await s.ingest([
      RawNotification(
          title: 'Yape!',
          text: '${names[r.nextInt(names.length)]} te envió un pago por S/ $amount',
          time: DateTime.now()),
    ]);
    if (!context.mounted) return;
    await showMessage(
        context,
        added > 0 ? 'Pago detectado' : 'Nada nuevo',
        added > 0
            ? 'Se agregó un pago de ejemplo. Míralo en la pestaña Pagos.'
            : 'No se pudo leer el monto o ya existía.');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final autoName = s.businessById(s.autoBusinessId)?.name ??
        (s.businesses.length == 1 ? s.businesses.first.name : 'Sin negocio');
    return CupertinoPageScaffold(
      backgroundColor: pageBg,
      child: CustomScrollView(slivers: [
        const SliverToBoxAdapter(child: ScreenHeader(title: 'Ajustes')),
        SliverToBoxAdapter(
          child: Column(children: [
            CupertinoListSection.insetGrouped(
              header: const Text('APARIENCIA'),
              children: [
                CupertinoListTile(
                  leading: const Icon(CupertinoIcons.paintbrush),
                  title: const Text('Pantalla de carga'),
                  additionalInfo: Text(AppearanceScreen.names[s.splashStyle]),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute<void>(builder: (_) => const AppearanceScreen()),
                  ),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: const Text('PAGOS AUTOMÁTICOS'),
              footer: Text(NotificationInbox.supported
                  ? 'TrackerGest lee solo las notificaciones de la app Yape, dentro de tu teléfono; no se envía nada a internet. '
                      'Si instalaste el APK fuera de Play Store, en Android 13 o superior entra primero a Info de la app → ⋮ → «Permitir ajustes restringidos».'
                  : 'La lectura de notificaciones solo funciona en la app Android. Aquí puedes probar el flujo con una notificación simulada.'),
              children: [
                if (NotificationInbox.supported) ...[
                  FutureBuilder<DateTime?>(
                    future: NotificationInbox.connectedAt(),
                    builder: (ctx, snap) => CupertinoListTile(
                      leading: Icon(snap.data != null ? CupertinoIcons.bell_fill : CupertinoIcons.bell_slash),
                      title: const Text('Última conexión'),
                      additionalInfo: Text(snap.data == null ? 'Sin activar' : dateFmt.format(snap.data!)),
                    ),
                  ),
                  CupertinoListTile(
                    leading: const Icon(CupertinoIcons.settings),
                    title: const Text('Activar acceso a notificaciones'),
                    trailing: const CupertinoListTileChevron(),
                    onTap: NotificationInbox.openSettings,
                  ),
                ],
                CupertinoListTile(
                  leading: const Icon(CupertinoIcons.briefcase),
                  title: const Text('Negocio por defecto'),
                  additionalInfo: Text(autoName),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _pickAutoBusiness(context),
                ),
                if (NotificationInbox.supported)
                  CupertinoListTile(
                    leading: const Icon(CupertinoIcons.checkmark_seal),
                    title: const Text('Detectados en esta sesión'),
                    additionalInfo: Text('${s.autoDetected}'),
                  ),
                CupertinoListTile(
                  leading: const Icon(CupertinoIcons.sparkles),
                  title: const Text('Simular notificación de Yape'),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _simulate(context),
                ),
              ],
            ),
            if (NotificationInbox.supported)
              CupertinoListSection.insetGrouped(
                header: const Text('COMPARTIR CAPTURAS'),
                footer: const Text(
                    'Desde WhatsApp o la galería: abre la captura → Compartir → TrackerGest. La app te preguntará a qué negocio pertenece.'),
                children: const [
                  CupertinoListTile(
                      leading: Icon(CupertinoIcons.share), title: Text('Compartir → TrackerGest')),
                ],
              ),
            CupertinoListSection.insetGrouped(
              header: const Text('EXPORTAR'),
              footer: const Text('El Excel trae una hoja de resumen, una hoja por negocio y una hoja con todos los pagos.'),
              children: [
                CupertinoListTile(
                  leading: const Icon(CupertinoIcons.doc_chart),
                  title: const Text('Exportar a Excel (.xlsx)'),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _exportExcel(context),
                ),
                CupertinoListTile(
                  leading: const Icon(CupertinoIcons.doc_on_clipboard),
                  title: const Text('Copiar como CSV'),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _copyCsv(context),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: const Text('ACERCA DE'),
              footer: const Text(
                  'Tus datos se guardan solo en este teléfono. Yape no ofrece API pública: el nombre se lee de la captura o de la notificación.'),
              children: const [
                CupertinoListTile(
                  leading: LogoMark(size: 36),
                  title: Text('TrackerGest'),
                  additionalInfo: Text('0.7.0'),
                ),
              ],
            ),
          ]),
        ),
        SliverPadding(padding: EdgeInsets.only(bottom: bottomInset(context))),
      ]),
    );
  }
}
