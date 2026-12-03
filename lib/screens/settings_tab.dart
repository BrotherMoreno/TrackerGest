import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../models/business.dart';
import '../services/export_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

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

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: CustomScrollView(slivers: [
        const CupertinoSliverNavigationBar(largeTitle: Text('Ajustes')),
        SliverToBoxAdapter(
          child: Column(children: [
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
                  'Tus datos se guardan solo en este teléfono. Yape no ofrece API pública: el nombre se lee de la captura.'),
              children: const [
                CupertinoListTile(title: Text('Versión'), additionalInfo: Text('0.2.5')),
              ],
            ),
          ]),
        ),
      ]),
    );
  }
}
