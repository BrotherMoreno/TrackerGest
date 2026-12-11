import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// Muestra la pantalla de carga elegida (mínimo ~2 s y hasta que carguen los datos)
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
    final s = AppScope.of(context);
    final ready = _minTime && s.loaded;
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
          : SplashView(key: const ValueKey('splash'), style: s.splashStyle),
    );
  }
}

/// Vista previa a pantalla completa (se cierra sola o al tocar).
class SplashPreview extends StatefulWidget {
  final int style;
  const SplashPreview({super.key, required this.style});
  @override
  State<SplashPreview> createState() => _SplashPreviewState();
}

class _SplashPreviewState extends State<SplashPreview> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => Navigator.of(context).maybePop(),
        child: SplashView(style: widget.style),
      );
}

/// 0 Clásico · 1 Barras · 2 Pulso · 3 Saludo · 4 Billete
class SplashView extends StatefulWidget {
  final int style;
  const SplashView({super.key, required this.style});
  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward();
  late final AnimationController _p =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  static const _weekdays = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
  static const _months = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.style == 2) _p.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    _p.dispose();
    super.dispose();
  }

  Animation<double> _iv(double a, double b, Curve curve) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: curve));

  Widget _slide(Animation<double> a, Widget child) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
          child: child,
        ),
      );

  Widget _title(Color brand, Animation<double> a) => _slide(
        a,
        Text('TrackerGest', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: brand)),
      );

  Widget _progress(Color brand) {
    final bar = _iv(0.0, 1.0, Curves.easeInOut);
    return SizedBox(
      width: 160,
      height: 4,
      child: AnimatedBuilder(
        animation: bar,
        builder: (_, __) => ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Stack(children: [
            Container(color: brand.withAlpha(40)),
            FractionallySizedBox(widthFactor: bar.value.clamp(0.0, 1.0), child: Container(color: brand)),
          ]),
        ),
      ),
    );
  }

  // ---- 0 · Clásico ----
  Widget _classic(Color brand) {
    final text = _iv(0.25, 0.65, Curves.easeOutCubic);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      FadeTransition(
        opacity: _iv(0.0, 0.25, Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.55, end: 1).animate(_iv(0.0, 0.45, Curves.easeOutBack)),
          child: const LogoMark(size: 120),
        ),
      ),
      const SizedBox(height: 24),
      _title(brand, text),
      const SizedBox(height: 6),
      FadeTransition(
        opacity: text,
        child: Text('Tus yapeos, ordenados por negocio',
            style: TextStyle(fontSize: 14, color: CupertinoColors.secondaryLabel.resolveFrom(context))),
      ),
      const SizedBox(height: 36),
      _progress(brand),
    ]);
  }

  // ---- 1 · Barras: crecen como en el logo ----
  Widget _bars(Color brand) {
    const heights = [46.0, 76.0, 108.0];
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: 120,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 3; i++)
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final a = _iv(0.05 + i * 0.12, 0.5 + i * 0.12, Curves.easeOutBack);
                return Container(
                  width: 24,
                  height: heights[i] * a.value.clamp(0.0, 1.15),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(12)),
                );
              },
            ),
        ]),
      ),
      const SizedBox(height: 28),
      _title(brand, _iv(0.55, 0.85, Curves.easeOutCubic)),
      const SizedBox(height: 36),
      _progress(brand),
    ]);
  }

  // ---- 2 · Pulso: ondas suaves alrededor del logo ----
  Widget _pulse(Color brand) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        width: 280,
        height: 280,
        child: Stack(alignment: Alignment.center, children: [
          AnimatedBuilder(
            animation: _p,
            builder: (_, __) => Stack(alignment: Alignment.center, children: [
              for (var k = 0; k < 2; k++)
                () {
                  final phase = (_p.value + k * 0.5) % 1.0;
                  final size = 120 + phase * 150;
                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: brand.withAlpha(((1 - phase) * 100).round()), width: 2),
                    ),
                  );
                }(),
            ]),
          ),
          FadeTransition(
            opacity: _iv(0.0, 0.3, Curves.easeOut),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1).animate(_iv(0.0, 0.5, Curves.easeOutBack)),
              child: const LogoMark(size: 120),
            ),
          ),
        ]),
      ),
      _title(brand, _iv(0.25, 0.65, Curves.easeOutCubic)),
    ]);
  }

  // ---- 3 · Saludo: buenos días + lo que recibiste hoy ----
  Widget _greeting(Color brand) {
    final s = AppScope.of(context);
    final now = DateTime.now();
    final g = now.hour < 12 ? 'Buenos días' : (now.hour < 19 ? 'Buenas tardes' : 'Buenas noches');
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final a = _iv(0.1, 0.55, Curves.easeOutCubic);
    final b = _iv(0.4, 0.85, Curves.easeOutCubic);
    final today = AppState.totalReceived(s.payments, Period.today);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      FadeTransition(opacity: _iv(0.0, 0.3, Curves.easeOut), child: const LogoMark(size: 76)),
      const SizedBox(height: 24),
      _slide(a, Text(g, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: CupertinoColors.label.resolveFrom(context)))),
      const SizedBox(height: 4),
      _slide(a, Text('${_weekdays[now.weekday - 1]}, ${now.day} de ${_months[now.month - 1]}',
          style: TextStyle(fontSize: 15, color: secondary))),
      const SizedBox(height: 28),
      _slide(
        b,
        !s.loaded
            ? const CupertinoActivityIndicator()
            : (today > 0
                ? Column(children: [
                    Text('Hoy recibiste', style: TextStyle(fontSize: 14, color: secondary)),
                    AnimatedAmount(today, style: numStyle(size: 36, weight: FontWeight.w800, color: brand)),
                  ])
                : Text('Aún no hay pagos hoy', style: TextStyle(fontSize: 15, color: secondary))),
      ),
    ]);
  }

  // ---- 4 · Billete: se dibuja y se arma solo ----
  Widget _bill(Color brand) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(size: const Size(230, 230), painter: _BillPainter(_c.value, brand)),
      ),
      const SizedBox(height: 8),
      _title(brand, _iv(0.7, 0.95, Curves.easeOutCubic)),
      const SizedBox(height: 36),
      _progress(brand),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final bg = CupertinoDynamicColor.resolve(
      const CupertinoDynamicColor.withBrightness(color: Color(0xFFF7F0FA), darkColor: Color(0xFF150F19)),
      context,
    );
    final brand = accent.resolveFrom(context);
    final Widget body;
    switch (widget.style) {
      case 1:
        body = _bars(brand);
      case 2:
        body = _pulse(brand);
      case 3:
        body = _greeting(brand);
      case 4:
        body = _bill(brand);
      default:
        body = _classic(brand);
    }
    return CupertinoPageScaffold(backgroundColor: bg, child: Center(child: body));
  }
}

/// Billete que se arma solo: borde → esquinas → círculo → barras → brillo.
/// Geometría en un lienzo de 1024 (la misma del logo).
class _BillPainter extends CustomPainter {
  final double t;
  final Color color;
  _BillPainter(this.t, this.color);

  static const _bill = Rect.fromLTRB(162, 302, 862, 722);
  static const _corners = <(Offset, double)>[
    (Offset(186, 326), 0), // arriba-izquierda
    (Offset(838, 326), math.pi / 2), // arriba-derecha
    (Offset(838, 698), math.pi), // abajo-derecha
    (Offset(186, 698), 3 * math.pi / 2), // abajo-izquierda
  ];
  static const _bars = <(double, double)>[(428, 76), (490, 122), (552, 172)]; // x, alto

  double _p(double a, double b, [Curve curve = Curves.easeInOut]) =>
      curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  void _stroke(Canvas c, Path path, double progress, double width) {
    if (progress <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final m in path.computeMetrics()) {
      c.drawPath(m.extractPath(0, m.length * progress), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024);
    final billR = RRect.fromRectAndRadius(_bill, const Radius.circular(60));

    final fill = _p(0.85, 1.0, Curves.easeOut);
    if (fill > 0) canvas.drawRRect(billR, Paint()..color = color.withAlpha((24 * fill).round()));

    _stroke(canvas, Path()..addRRect(billR), _p(0.0, 0.38), 48);

    for (var i = 0; i < _corners.length; i++) {
      final (center, start) = _corners[i];
      final arc = Path()..addArc(Rect.fromCircle(center: center, radius: 96), start, math.pi / 2);
      _stroke(canvas, arc, _p(0.30 + i * 0.05, 0.56 + i * 0.04), 32);
    }

    _stroke(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 512), radius: 152)),
        _p(0.50, 0.74), 32);

    for (var i = 0; i < _bars.length; i++) {
      final g = _p(0.68 + i * 0.06, 0.92, Curves.easeOutBack);
      if (g <= 0) continue;
      final h = _bars[i].$2 * g;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(_bars[i].$1, 590 - h, 44, h), const Radius.circular(22)),
        Paint()..color = color,
      );
    }

    // brillo que cruza el billete al terminar
    final sh = _p(0.88, 1.0);
    if (sh > 0 && sh < 1) {
      canvas.save();
      canvas.clipRRect(billR);
      final x = 100 + 820 * sh;
      canvas.drawRect(
        Rect.fromLTRB(x - 70, 302, x + 70, 722),
        Paint()
          ..shader = ui.Gradient.linear(Offset(x - 70, 0), Offset(x + 70, 0),
              const [Color(0x00FFFFFF), Color(0x70FFFFFF), Color(0x00FFFFFF)], const [0, 0.5, 1]),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BillPainter o) => o.t != t || o.color != color;
}
