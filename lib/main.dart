import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'screens/home_shell.dart';
import 'screens/splash_gate.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) => FlutterError.dumpErrorToConsole(d);
  runApp(const YapeTrackerApp());
}

class YapeTrackerApp extends StatefulWidget {
  const YapeTrackerApp({super.key});
  @override
  State<YapeTrackerApp> createState() => _YapeTrackerAppState();
}

class _YapeTrackerAppState extends State<YapeTrackerApp> with WidgetsBindingObserver {
  final AppState _state = AppState();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.load().then((_) => _state.poll());
    // Con la app abierta, revisa cada 10 s si llegaron pagos por notificación.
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
