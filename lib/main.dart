import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_shell.dart';
import 'screens/splash_gate.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) => FlutterError.dumpErrorToConsole(d);
  var splash = 0;
  try {
    // Se lee antes de dibujar nada para que la pantalla de carga salga ya con el estilo elegido.
    splash = (await SharedPreferences.getInstance()).getInt('splash_style') ?? 0;
  } catch (_) {}
  runApp(YapeTrackerApp(splashStyle: splash));
}

class YapeTrackerApp extends StatefulWidget {
  final int splashStyle;
  const YapeTrackerApp({super.key, this.splashStyle = 0});
  @override
  State<YapeTrackerApp> createState() => _YapeTrackerAppState();
}

class _YapeTrackerAppState extends State<YapeTrackerApp> with WidgetsBindingObserver {
  late final AppState _state = AppState(splashStyle: widget.splashStyle);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.load().then((_) => _state.poll());
    // Con la app abierta, revisa cada 10 s si llegaron pagos por notificación o capturas compartidas.
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _state.poll());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _state.poll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
        state: _state,
        child: const CupertinoApp(
          title: 'TrackerGest',
          debugShowCheckedModeBanner: false,
          theme: CupertinoThemeData(primaryColor: accent),
          home: SplashGate(child: HomeShell()),
        ),
      );
}
