import 'package:flutter/cupertino.dart';
import '../state/app_state.dart';
import 'businesses_tab.dart';
import 'payments_tab.dart';
import 'settings_tab.dart';
import 'summary_tab.dart';

/// Barra de pestañas inferior (patrón iOS) con cuatro secciones.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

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
      return const CupertinoPageScaffold(child: Center(child: CupertinoActivityIndicator()));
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
