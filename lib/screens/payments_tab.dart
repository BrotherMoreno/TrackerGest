import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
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

  Widget _chip(AppState s, String label, int? value) {
    final sel = s.filterBusinessId == value;
    final brand = deepAccent.resolveFrom(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        s.setFilter(value);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? brand : cardColor(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: sel ? brand : CupertinoColors.separator.resolveFrom(context), width: 0.8),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: sel ? onDeepAccent.resolveFrom(context) : CupertinoColors.label.resolveFrom(context))),
        ),
      ),
    );
  }

  Widget _group(AppState s, List<YapePayment> items, int gi) {
    final day = items.first.dateTime;
    final allRecv = items.every((x) => x.direction == Direction.received);
    final right = allRecv
        ? '+${moneyText(items.fold<double>(0, (a, x) => a + x.amount))}'
        : '${items.length} ${items.length == 1 ? 'movimiento' : 'movimientos'}';
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final sep = CupertinoColors.separator.resolveFrom(context);

    return FadeSlideIn(
      key: ValueKey('g${day.year}-${day.month}-${day.day}'),
      index: gi,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
          child: Row(children: [
            Expanded(
              child: Text(dayLabel(day),
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.4, color: secondary)),
            ),
            Text(right,
                style: numStyle(size: 12, color: allRecv ? deepAccent.resolveFrom(context) : secondary)),
          ]),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(20),
            boxShadow: softShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) Container(height: 0.5, margin: const EdgeInsets.only(left: 68), color: sep),
                _PaymentRow(payment: items[i], showBusiness: s.filterBusinessId == null),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final shown = s.visible.where((x) => x.name.toLowerCase().contains(_query.toLowerCase())).toList();
    final groups = <String, List<YapePayment>>{};
    for (final x in shown) {
      (groups['${x.dateTime.year}-${x.dateTime.month}-${x.dateTime.day}'] ??= []).add(x);
    }
    final hasLoose = s.paymentsOf(null).isNotEmpty;

    return CupertinoPageScaffold(
      backgroundColor: pageBg,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: ScreenHeader(
            title: 'Pagos',
            trailing: PillButton(label: 'Nuevo', icon: CupertinoIcons.add, onTap: () => importFlow(context)),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: CupertinoSearchTextField(
              placeholder: 'Buscar por nombre',
              backgroundColor: cardColor(context),
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
        if (s.businesses.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(spacing: 8, children: [
                _chip(s, 'Todos', null),
                for (final b in s.businesses) _chip(s, b.name, b.id),
                if (hasLoose) _chip(s, 'Sin negocio', AppState.looseFilter),
              ]),
            ),
          ),
        if (s.busy)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                CupertinoActivityIndicator(),
                SizedBox(width: 8),
                Text('Leyendo capturas…'),
              ]),
            ),
          ),
        if (shown.isEmpty && !s.busy)
          const SliverToBoxAdapter(
            child: EmptyState(
                icon: CupertinoIcons.tray,
                title: 'Sin pagos',
                message: 'Toca «Nuevo» para importar capturas de Yape.'),
          ),
        if (groups.isNotEmpty)
          SliverToBoxAdapter(
            child: Column(children: [
              for (var gi = 0; gi < groups.length; gi++) _group(s, groups.values.elementAt(gi), gi),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: deepAccent.resolveFrom(context).withAlpha(24),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Icon(CupertinoIcons.arrow_left, size: 18, color: deepAccent.resolveFrom(context)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Desliza hacia la izquierda para borrar un registro.',
                        style: TextStyle(fontSize: 13)),
                  ),
                ]),
              ),
            ]),
          ),
        SliverPadding(padding: EdgeInsets.only(bottom: bottomInset(context))),
      ]),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final YapePayment payment;
  final bool showBusiness;
  const _PaymentRow({required this.payment, required this.showBusiness});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final x = payment;
    final biz = s.businessById(x.businessId);
    final recv = x.direction == Direction.received;
    final circle = recv
        ? CupertinoDynamicColor.resolve(businessColor(biz), context)
        : CupertinoColors.systemOrange.resolveFrom(context);
    final sub = '${timeFmt.format(x.dateTime)}'
        '${showBusiness ? ' · ${biz?.name ?? 'Sin negocio'}' : ''}';

    return Dismissible(
      key: ValueKey('pay${x.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: CupertinoColors.systemRed,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        child: const Icon(CupertinoIcons.delete, color: CupertinoColors.white),
      ),
      confirmDismiss: (_) => confirmDestructive(context,
          title: '¿Borrar este pago?', message: x.name, action: 'Borrar pago'),
      onDismissed: (_) => s.deletePayment(x),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).push(
          CupertinoPageRoute<void>(fullscreenDialog: true, builder: (_) => PaymentForm(payment: x)),
        ),
        child: Container(
          color: cardColor(context),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Semantics(
              label: recv ? 'Recibido' : 'Enviado',
              child: ColorDot(
                  color: circle,
                  size: 40,
                  icon: recv ? CupertinoIcons.arrow_down_left : CupertinoIcons.arrow_up_right),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: CupertinoColors.secondaryLabel.resolveFrom(context))),
              ]),
            ),
            const SizedBox(width: 8),
            Text(
              '${recv ? '+' : '-'}${moneyText(x.amount)}',
              style: numStyle(
                  size: 15,
                  color: recv
                      ? deepAccent.resolveFrom(context)
                      : CupertinoColors.systemRed.resolveFrom(context)),
            ),
          ]),
        ),
      ),
    );
  }
}
