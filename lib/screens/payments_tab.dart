import 'package:flutter/cupertino.dart';
import '../models/business.dart';
import '../models/yape_payment.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/import_flow.dart';
import 'payment_form.dart';

class PaymentsTab extends StatefulWidget {
  const PaymentsTab({super.key});
  @override
  State<PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<PaymentsTab> {
  String _query = '';

  Future<void> _pickFilter(AppState s) async {
    final b = await chooseBusiness(context, s.businesses, includeAll: true);
    if (b == null) return;
    s.setFilter(b.id == allBusinesses.id ? null : b.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final filterBiz = s.businessById(s.filterBusinessId);
    final shown = s.visible
        .where((x) => x.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: CustomScrollView(slivers: [
        CupertinoSliverNavigationBar(
          largeTitle: const Text('Pagos'),
          trailing: NavIconButton(
              icon: CupertinoIcons.add_circled,
              label: 'Importar capturas',
              onPressed: () => importFlow(context)),
        ),
        SliverToBoxAdapter(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: CupertinoSearchTextField(
                placeholder: 'Buscar por nombre',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            if (s.businesses.length > 1)
              CupertinoListSection.insetGrouped(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                children: [
                  CupertinoListTile(
                    title: const Text('Negocio'),
                    additionalInfo: Text(filterBiz?.name ?? 'Todos'),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () => _pickFilter(s),
                  ),
                ],
              ),
            if (s.busy)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CupertinoActivityIndicator(),
                  SizedBox(width: 8),
                  Text('Leyendo capturas…'),
                ]),
              ),
            if (shown.isEmpty && !s.busy)
              const EmptyState(
                  icon: CupertinoIcons.tray,
                  title: 'Sin pagos',
                  message: 'Toca + arriba a la derecha para importar capturas de Yape.')
            else if (shown.isNotEmpty)
              CupertinoListSection.insetGrouped(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                footer: const Text('Desliza hacia la izquierda para borrar.'),
                children: [
                  for (var i = 0; i < shown.length; i++)
                    FadeSlideIn(
                      key: ValueKey('fs${shown[i].id}'),
                      index: i,
                      child: _PaymentTile(payment: shown[i], showBusiness: filterBiz == null),
                    ),
                ],
              ),
          ]),
        ),
      ]),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final YapePayment payment;
  final bool showBusiness;
  const _PaymentTile({required this.payment, required this.showBusiness});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final x = payment;
    final biz = s.businessById(x.businessId);
    final recv = x.direction == Direction.received;
    return Dismissible(
      key: ValueKey('pay${x.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: CupertinoColors.systemRed,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(CupertinoIcons.delete, color: CupertinoColors.white),
      ),
      confirmDismiss: (_) => confirmDestructive(context,
          title: '¿Borrar este pago?', message: x.name, action: 'Borrar pago'),
      onDismissed: (_) => s.deletePayment(x),
      child: CupertinoListTile(
        leading: Semantics(
          label: recv ? 'Recibido' : 'Enviado',
          child: ColorDot(
              color: businessColor(biz),
              icon: recv ? CupertinoIcons.arrow_down_left : CupertinoIcons.arrow_up_right),
        ),
        title: Text(x.name),
        subtitle: Text('${dateFmt.format(x.dateTime)}${showBusiness && biz != null ? ' · ${biz.name}' : ''}'),
        trailing: Text(
          '${recv ? '+' : '−'}${moneyText(x.amount)}',
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: recv
                  ? CupertinoColors.systemGreen.resolveFrom(context)
                  : CupertinoColors.systemRed.resolveFrom(context)),
        ),
        onTap: () => Navigator.of(context).push(
          CupertinoPageRoute<void>(fullscreenDialog: true, builder: (_) => PaymentForm(payment: x)),
        ),
      ),
    );
  }
}
