import 'package:flutter/cupertino.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Muestra la pantalla de carga animada al abrir la app (mínimo ~2 s y hasta que carguen los datos)
/// y luego hace un fundido hacia la app.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _minTime = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _minTime = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ready = _minTime && AppScope.of(context).loaded;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 650),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      child: ready
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : const _Splash(key: ValueKey('splash')),
    );
  }
}

class _Splash extends StatefulWidget {
  const _Splash({super.key});
  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _iv(double a, double b, Curve curve) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: curve));

  @override
  Widget build(BuildContext context) {
    final bg = CupertinoDynamicColor.resolve(
      const CupertinoDynamicColor.withBrightness(color: Color(0xFFF7F0FA), darkColor: Color(0xFF150F19)),
      context,
    );
    final brand = accent.resolveFrom(context);
    final fadeLogo = _iv(0.0, 0.25, Curves.easeOut);
    final popLogo = _iv(0.0, 0.45, Curves.easeOutBack);
    final text = _iv(0.25, 0.65, Curves.easeOutCubic);
    final bar = _iv(0.0, 1.0, Curves.easeInOut);

    return CupertinoPageScaffold(
      backgroundColor: bg,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FadeTransition(
            opacity: fadeLogo,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.55, end: 1).animate(popLogo),
              child: const LogoMark(size: 120),
            ),
          ),
          const SizedBox(height: 24),
          FadeTransition(
            opacity: text,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(text),
              child: Text('TrackerGest',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: brand)),
            ),
          ),
          const SizedBox(height: 6),
          FadeTransition(
            opacity: text,
            child: Text('Tus yapeos, ordenados por negocio',
                style: TextStyle(fontSize: 14, color: CupertinoColors.secondaryLabel.resolveFrom(context))),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: 160,
            height: 4,
            child: AnimatedBuilder(
              animation: bar,
              builder: (_, __) => ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Stack(children: [
                  Container(color: brand.withAlpha(40)),
                  FractionallySizedBox(
                    widthFactor: bar.value.clamp(0.0, 1.0),
                    child: Container(color: brand),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
