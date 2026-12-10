import '../models/yape_payment.dart';

enum ChartRange { week, month, year }

class BarDatum {
  final String label;
  final double value;
  final bool highlight; // hoy / semana actual / mes actual
  const BarDatum(this.label, this.value, {this.highlight = false});
}

class Stats {
  static const _days = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
  static const _months = ['E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

  static Iterable<YapePayment> _received(Iterable<YapePayment> l) =>
      l.where((x) => x.direction == Direction.received);

  static String title(ChartRange r) {
    switch (r) {
      case ChartRange.week:
        return 'últimos 7 días';
      case ChartRange.month:
        return 'este mes';
      case ChartRange.year:
        return 'este año';
    }
  }

  /// Inicio (inclusive) del periodo elegido.
  static DateTime start(ChartRange r, DateTime now) {
    switch (r) {
      case ChartRange.week:
        return DateTime(now.year, now.month, now.day - 6);
      case ChartRange.month:
        return DateTime(now.year, now.month, 1);
      case ChartRange.year:
        return DateTime(now.year, 1, 1);
    }
  }

  static bool inRange(DateTime d, ChartRange r, DateTime now) {
    final s = start(r, now);
    final end = DateTime(now.year, now.month, now.day + 1);
    return !d.isBefore(s) && d.isBefore(end);
  }

  static double total(Iterable<YapePayment> all, ChartRange r, DateTime now) => _received(all)
      .where((x) => inRange(x.dateTime, r, now))
      .fold(0.0, (s, x) => s + x.amount);

  static List<BarDatum> bars(Iterable<YapePayment> all, ChartRange r, DateTime now) {
    final rec = _received(all).toList();
    switch (r) {
      case ChartRange.week:
        return [
          for (var i = 6; i >= 0; i--)
            () {
              final day = DateTime(now.year, now.month, now.day - i);
              final v = rec
                  .where((x) =>
                      x.dateTime.year == day.year &&
                      x.dateTime.month == day.month &&
                      x.dateTime.day == day.day)
                  .fold(0.0, (s, x) => s + x.amount);
              return BarDatum(_days[day.weekday - 1], v, highlight: i == 0);
            }()
        ];
      case ChartRange.month:
        final last = DateTime(now.year, now.month + 1, 0).day;
        final out = <BarDatum>[];
        for (var s = 1, n = 1; s <= last; s += 7, n++) {
          final e = (s + 6) > last ? last : s + 6;
          final v = rec
              .where((x) =>
                  x.dateTime.year == now.year &&
                  x.dateTime.month == now.month &&
                  x.dateTime.day >= s &&
                  x.dateTime.day <= e)
              .fold(0.0, (a, x) => a + x.amount);
          out.add(BarDatum('S$n', v, highlight: now.day >= s && now.day <= e));
        }
        return out;
      case ChartRange.year:
        return [
          for (var m = 1; m <= 12; m++)
            BarDatum(
              _months[m - 1],
              rec
                  .where((x) => x.dateTime.year == now.year && x.dateTime.month == m)
                  .fold(0.0, (s, x) => s + x.amount),
              highlight: m == now.month,
            )
        ];
    }
  }
}
