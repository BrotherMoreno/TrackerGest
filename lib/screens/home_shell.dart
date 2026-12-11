import 'package:flutter/cupertino.dart';
import '../models/business.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/floating_tab_bar.dart';
import 'businesses_tab.dart';
import 'payments_tab.dart';
import 'settings_tab.dart';
import 'summary_tab.dart';

/// Cuatro secciones con barra de pestañas flotante.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _handling = false;
  bool _warned = false;
  final Set<int> _built = {0}; // las pestañas se crean al visitarlas (así animan su entrada)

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
          child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Text(s.error!)),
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

    _built.add(s.tabIndex);
    const tabs = <Widget>[SummaryTab(), PaymentsTab(), BusinessesTab(), SettingsTab()];
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return CupertinoPageScaffold(
      backgroundColor: pageBg,
      resizeToAvoidBottomInset: false,
      child: Stack(children: [
        Positioned.fill(
          child: IndexedStack(
            index: s.tabIndex,
            children: [
              for (var i = 0; i < tabs.length; i++) _built.contains(i) ? tabs[i] : const SizedBox.shrink(),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            offset: keyboardOpen ? const Offset(0, 1.8) : Offset.zero,
            child: FloatingTabBar(index: s.tabIndex, onTap: s.goToTab),
          ),
        ),
      ]),
    );
  }
}
