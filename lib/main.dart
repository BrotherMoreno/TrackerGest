import 'package:flutter/cupertino.dart';
import 'screens/home_shell.dart';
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

class _YapeTrackerAppState extends State<YapeTrackerApp> {
  late final AppState _state = AppState()..load();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
        state: _state,
        child: const CupertinoApp(
          title: 'Yape Tracker',
          debugShowCheckedModeBanner: false,
          theme: CupertinoThemeData(primaryColor: accent),
          home: HomeShell(),
        ),
      );
}
