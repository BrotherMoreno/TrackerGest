import 'package:flutter/cupertino.dart';
import '../models/yape_payment.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key});

  Widget _row(String label, double v) => CupertinoListTile(
        title: Text(label),
        trailing: Text(moneyText(v), style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final loose = s.paymentsOf(null);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: CustomScrollView(slivers: [
        const CupertinoSliverNavigationBar(largeTitle: Text('Resumen')),
        SliverToBoxAdapter(
          child: s.payments.isEmpty
              ? const EmptyState(
                  icon: CupertinoIcons.tray,
                  title: 'Aún no hay pagos',
                  message: 'Ve a la pestaña Pagos y toca + para importar tus capturas de Yape.')
              : Column(children: [
                  CupertinoListSection.insetGrouped(
                    header: const Text('RECIBIDO · TODOS LOS NEGOCIOS'),
                    children: [
                      _row('Hoy', AppState.totalReceived(s.payments, Period.today)),
                      _row('Este mes', AppState.totalReceived(s.payments, Period.month)),
                      _row('Total', AppState.totalReceived(s.payments, Period.all)),
                    ],
                  ),
                  if (s.businesses.isNotEmpty || loose.isNotEmpty)
                    CupertinoListSection.insetGrouped(
                      header: const Text('POR NEGOCIO · ESTE MES'),
                      children: [
                        for (final b in s.businesses)
                          CupertinoListTile(
                            leading: ColorDot(color: businessColor(b), size: 14),
                            title: Text(b.name),
                            subtitle: Text('Total ${moneyText(AppState.totalReceived(s.paymentsOf(b.id), Period.all))}'),
                            trailing: Text(
                              moneyText(AppState.totalReceived(s.paymentsOf(b.id), Period.month)),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        if (loose.isNotEmpty)
                          CupertinoListTile(
                            leading: const ColorDot(color: CupertinoColors.systemGrey, size: 14),
                            title: const Text('Sin negocio'),
                            trailing: Text(
                              moneyText(AppState.totalReceived(loose, Period.month)),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  CupertinoListSection.insetGrouped(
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
                ]),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ]),
    );
  }
}
