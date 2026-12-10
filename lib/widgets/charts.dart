import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import '../services/stats.dart';
import '../theme.dart';

/// Monto que «cuenta» hasta su valor y se anima cada vez que cambia.
class AnimatedAmount extends StatelessWidget {
  final double value;
  final TextStyle? style;
  const AnimatedAmount(this.value, {super.key, this.style});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(money.format(v), style: style),
      );
}

/// Aparece con un fundido y un pequeño desplazamiento; [index] escalona la entrada.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final delay = math.min(index, 8) * 70;
    final total = 420 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: c),
      ),
      child: child,
    );
  }
}

// ============================ Barras ============================
class BarsChart extends StatefulWidget {
  final List<BarDatum> data;
  const BarsChart({super.key, required this.data});

  @override
  State<BarsChart> createState() => _BarsChartState();
}

class _BarsChartState extends State<BarsChart> {
  int? _sel;

  @override
  Widget build(BuildContext context) {
    final bar = accent.resolveFrom(context);
    final data = widget.data;
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) {
          final i = (d.localPosition.dx / (w / data.length)).floor();
          setState(() => _sel = (i >= 0 && i < data.length && _sel != i) ? i : null);
        },
        child: TweenAnimationBuilder<double>(
          key: ValueKey(data.map((e) => e.value).join(',')),
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1000),
          builder: (_, t, __) => CustomPaint(
            size: Size(w, 190),
            painter: _BarsPainter(
              data: data,
              t: t,
              sel: _sel,
              bar: bar,
              dim: bar.withAlpha(80),
              label: CupertinoColors.secondaryLabel.resolveFrom(context),
              text: CupertinoColors.label.resolveFrom(context),
              grid: CupertinoColors.separator.resolveFrom(context),
            ),
          ),
        ),
      );
    });
  }
}

class _BarsPainter extends CustomPainter {
  final List<BarDatum> data;
  final double t;
  final int? sel;
  final Color bar, dim, label, text, grid;
  _BarsPainter({
    required this.data,
    required this.t,
    required this.sel,
    required this.bar,
    required this.dim,
    required this.label,
    required this.text,
    required this.grid,
  });

  void _text(Canvas c, String s, Offset center, Color color, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  String _short(double v) => v % 1 == 0 ? 'S/ ${v.toStringAsFixed(0)}' : 'S/ ${v.toStringAsFixed(2)}';

  @override
  void paint(Canvas canvas, Size size) {
    const labelH = 22.0, topPad = 26.0;
    final chartH = size.height - labelH - topPad;
    final maxV = data.fold<double>(0, (m, e) => math.max(m, e.value));
    final top = maxV <= 0 ? 1.0 : maxV;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 0.5;
    for (var g = 0; g <= 3; g++) {
      final y = topPad + chartH * g / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final n = data.length;
    final slot = size.width / n;
    final bw = math.min(slot * 0.58, 34.0);
    for (var i = 0; i < n; i++) {
      final d = data[i];
      final tt = Curves.easeOutCubic.transform(((t * (1 + 0.06 * n)) - 0.06 * i).clamp(0.0, 1.0));
      final h = (d.value / top) * chartH * tt;
      final hh = d.value > 0 ? math.max(h, 3.0 * tt) : 0.0;
      final cx = slot * i + slot / 2;
      final on = sel == null ? d.highlight : sel == i;
      if (hh > 0) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - bw / 2, topPad + chartH - hh, bw, hh),
          const Radius.circular(8),
        );
        canvas.drawRRect(r, Paint()..color = on ? bar : dim);
      }
      if (on && d.value > 0 && tt > 0.9) {
        _text(canvas, _short(d.value), Offset(cx, math.max(10, topPad + chartH - hh - 12)), text,
            bold: true);
      }
      _text(canvas, d.label, Offset(cx, size.height - labelH / 2), on ? text : label, bold: on);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter o) => o.t != t || o.sel != sel || o.data != data || o.bar != bar;
}

// ============================ Dona ============================
class DonutSlice {
  final String label;
  final double value;
  final Color color;
  const DonutSlice(this.label, this.value, this.color);
}

class DonutChart extends StatelessWidget {
  final List<DonutSlice> slices;
  final double total;
  final double size;
  const DonutChart({super.key, required this.slices, required this.total, this.size = 150});

  @override
  Widget build(BuildContext context) {
    final track = CupertinoColors.systemFill.resolveFrom(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(slices.map((e) => e.value).join(',')),
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (ctx, t, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: Size.square(size), painter: _DonutPainter(slices, t, track)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Total',
                style: TextStyle(fontSize: 12, color: CupertinoColors.secondaryLabel.resolveFrom(ctx))),
            AnimatedAmount(total, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
        ]),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSlice> slices;
  final double t;
  final Color track;
  _DonutPainter(this.slices, this.t, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 22.0, gap = 0.05;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    final total = slices.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final s in slices) {
      if (s.value <= 0) continue;
      final sweep = s.value / total * 2 * math.pi * t;
      final g = slices.where((e) => e.value > 0).length > 1 ? gap : 0.0;
      canvas.drawArc(
        rect,
        start + g / 2,
        math.max(0.0, sweep - g),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.butt
          ..color = s.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter o) => o.t != t || o.slices != slices || o.track != track;
}
