import 'package:flutter/cupertino.dart';
import '../models/yape_payment.dart';
import '../services/stats.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class SummaryTab extends StatefulWidget {
  const SummaryTab({super.key});
  @override
  State<SummaryTab> createState() => _SummaryTabState();
}

class _SummaryTabState extends State<SummaryTab> {
  ChartRange _range = ChartRange.week;

  Widget _card(BuildContext context, Widget child) => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
          borderRadius: BorderRadius.circular(20),
          boxShadow: softShadow,
        ),
        child: child,
      );

  Widget _row(String label, double v) => CupertinoListTile(
        title: Text(label),
        trailing: AnimatedAmount(v, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final now = DateTime.now();
    final secondary = TextStyle(fontSize: 13, color: CupertinoColors.secondaryLabel.resolveFrom(context));

    final rangeTotal = Stats.total(s.payments, _range, now);
    final bars = Stats.bars(s.payments, _range, now);

    // Dona: ingresos del periodo por negocio
    final slices = <DonutSlice>[];
    final legend = <Widget>[];
    void addSlice(String name, Color color, double value) {
      final c = CupertinoDynamicColor.resolve(color, context);
      if (value > 0) slices.add(DonutSlice(name, value, c));
      final pct = rangeTotal > 0 ? (value / rangeTotal * 100) : 0.0;
      legend.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ColorDot(color: c, size: 10),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${moneyText(value)} · ${pct.toStringAsFixed(0)}%', style: secondary),
            ]),
          ),
        ]),
      ));
    }

    for (final b in s.businesses) {
      addSlice(b.name, businessColor(b), Stats.total(s.paymentsOf(b.id), _range, now));
    }
    final loose = s.paymentsOf(null);
    if (loose.isNotEmpty) {
      addSlice('Sin negocio', CupertinoColors.systemGrey, Stats.total(loose, _range, now));
    }

    return CupertinoPageScaffold(
      backgroundColor: pageBg,
      child: CustomScrollView(slivers: [
        const SliverToBoxAdapter(child: ScreenHeader(title: 'Resumen')),
        SliverToBoxAdapter(
          child: s.payments.isEmpty
              ? const EmptyState(
                  icon: CupertinoIcons.tray,
                  title: 'Aún no hay pagos',
                  message: 'Ve a la pestaña Pagos y toca + para importar tus capturas de Yape.')
              : Column(children: [
                  FadeSlideIn(
                    index: 0,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: CupertinoSlidingSegmentedControl<ChartRange>(
                        groupValue: _range,
                        children: const {
                          ChartRange.week: Padding(padding: EdgeInsets.all(6), child: Text('7 días')),
                          ChartRange.month: Padding(padding: EdgeInsets.all(6), child: Text('Mes')),
                          ChartRange.year: Padding(padding: EdgeInsets.all(6), child: Text('Año')),
                        },
                        onValueChanged: (v) => setState(() => _range = v ?? _range),
                      ),
                    ),
                  ),
                  FadeSlideIn(
                    index: 1,
                    child: _card(
                      context,
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Recibido · ${Stats.title(_range)}', style: secondary),
                        const SizedBox(height: 2),
                        AnimatedAmount(rangeTotal,
                            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        BarsChart(key: ValueKey(_range), data: bars),
                        const SizedBox(height: 4),
                        Text('Toca una barra para ver su monto.', style: secondary),
                      ]),
                    ),
                  ),
                  FadeSlideIn(
                    index: 2,
                    child: _card(
                      context,
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Por negocio · ${Stats.title(_range)}', style: secondary),
                        const SizedBox(height: 12),
                        if (rangeTotal <= 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: Text('Sin pagos recibidos en este periodo.', style: secondary)),
                          )
                        else
                          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                            DonutChart(slices: slices, total: rangeTotal, size: 150),
                            const SizedBox(width: 16),
                            Expanded(child: Column(children: legend)),
                          ]),
                      ]),
                    ),
                  ),
                  FadeSlideIn(
                    index: 3,
                    child: CupertinoListSection.insetGrouped(
                      header: const Text('RECIBIDO · TODOS LOS NEGOCIOS'),
                      children: [
                        _row('Hoy', AppState.totalReceived(s.payments, Period.today)),
                        _row('Este mes', AppState.totalReceived(s.payments, Period.month)),
                        _row('Total', AppState.totalReceived(s.payments, Period.all)),
                      ],
                    ),
                  ),
                  FadeSlideIn(
                    index: 4,
                    child: CupertinoListSection.insetGrouped(
                      header: const Text('ÚLTIMOS PAGOS'),
                      children: [
                        for (final x in s.payments.take(5))
                          CupertinoListTile(
                            title: Text(x.name),
                            subtitle: Text(dateFmt.format(x.dateTime)),
                            trailing: Text(
                              '${x.direction == Direction.received ? '+' : '−'}${moneyText(x.amount)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: x.direction == Direction.received
                                      ? CupertinoColors.systemGreen.resolveFrom(context)
                                      : CupertinoColors.systemRed.resolveFrom(context)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ]),
        ),
        SliverPadding(padding: EdgeInsets.only(bottom: bottomInset(context))),
      ]),
    );
  }
}
