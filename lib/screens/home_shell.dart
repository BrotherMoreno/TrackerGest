import 'package:flutter/cupertino.dart';
import '../models/business.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'businesses_tab.dart';
import 'payments_tab.dart';
import 'settings_tab.dart';
import 'summary_tab.dart';

/// Barra de pestañas inferior (patrón iOS) con cuatro secciones.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _handling = false;
  bool _warned = false;

  /// Capturas recibidas con «Compartir»: pregunta el negocio y las importa.
  Future<void> _handleShared(AppState s) async {
    if (_handling) return;
    _handling = true;
    try {
      if (s.businesses.isEmpty) {
        if (!_warned) {
          _warned = true;
          await showMessage(context, 'Capturas recibidas',
              'Crea un negocio en la pestaña Negocios y se importarán.');
        }
        return;
      }
      final n = s.sharedQueue.length;
      final Business? target = s.businesses.length == 1
          ? s.businesses.first
          : await chooseBusiness(context, s.businesses,
              message: 'Recibiste $n captura${n == 1 ? '' : 's'}. ¿A qué negocio pertenecen?');
      if (!mounted) return;
      if (target == null) {
        await s.discardShared();
        return;
      }
      final msg = await s.importShared(target.id!);
      if (!mounted) return;
      await showMessage(context, 'Capturas importadas', '$msg\nToca cada pago para revisar los datos.');
    } finally {
      _handling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (s.error != null) {
      return CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(middle: Text('Error al iniciar')),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(s.error!),
          ),
        ),
      );
    }
    if (!s.loaded) {
      return const CupertinoPageScaffold(
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            LogoMark(size: 96),
            SizedBox(height: 20),
            CupertinoActivityIndicator(),
          ]),
        ),
      );
    }
    if (s.sharedQueue.isNotEmpty && !_handling) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleShared(s);
      });
    }
    const tabs = <Widget>[SummaryTab(), PaymentsTab(), BusinessesTab(), SettingsTab()];
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(items: const [
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_pie),
            activeIcon: Icon(CupertinoIcons.chart_pie_fill),
            label: 'Resumen'),
        BottomNavigationBarItem(icon: Icon(CupertinoIcons.list_bullet), label: 'Pagos'),
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.briefcase),
            activeIcon: Icon(CupertinoIcons.briefcase_fill),
            label: 'Negocios'),
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.gear),
            activeIcon: Icon(CupertinoIcons.gear_solid),
            label: 'Ajustes'),
      ]),
      tabBuilder: (context, i) => CupertinoTabView(builder: (_) => tabs[i]),
    );
  }
}
