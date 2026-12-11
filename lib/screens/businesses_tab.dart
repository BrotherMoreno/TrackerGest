import 'package:flutter/cupertino.dart';
import '../models/business.dart';
import '../models/yape_payment.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class BusinessesTab extends StatelessWidget {
  const BusinessesTab({super.key});

  void _open(BuildContext context, [Business? b]) => Navigator.of(context).push(
        CupertinoPageRoute<void>(fullscreenDialog: true, builder: (_) => BusinessForm(business: b)),
      );

  static int _monthCount(Iterable<YapePayment> l) {
    final now = DateTime.now();
    return l.where((x) => x.dateTime.year == now.year && x.dateTime.month == now.month).length;
  }

  /// Barra de progreso animada con el color del negocio.
  Widget _bar(Color color, double fraction) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: fraction.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(children: [
            Container(height: 7, color: color.withAlpha(40)),
            FractionallySizedBox(widthFactor: v, child: Container(height: 7, color: color)),
          ]),
        ),
      );

  Widget _card(BuildContext context, {required Widget child, bool dashed = false}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(22),
          boxShadow: dashed ? null : softShadow,
          border: dashed
              ? Border.all(color: CupertinoColors.separator.resolveFrom(context), width: 0.8)
              : null,
        ),
        child: child,
      );

  Widget _amountCol(BuildContext context, double value, double pct) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedAmount(value, style: numStyle(size: 16, weight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text('${(pct * 100).toStringAsFixed(0)}%',
              style: TextStyle(fontSize: 12, color: CupertinoColors.secondaryLabel.resolveFrom(context))),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    final monthOf = {
      for (final b in s.businesses) b.id: AppState.totalReceived(s.paymentsOf(b.id), Period.month),
    };
    final looseList = s.paymentsOf(null);
    final looseMonth = AppState.totalReceived(looseList, Period.month);
    final activeTotal = monthOf.values.fold<double>(0, (a, v) => a + v);
    final grand = activeTotal + looseMonth; // los % se calculan sobre todo lo recibido
    final assignedCount = s.payments.length - looseList.length;

    return CupertinoPageScaffold(
      backgroundColor: pageBg,
      child: CustomScrollView(slivers: [
        const SliverToBoxAdapter(child: ScreenHeader(title: 'Negocios')),
        SliverToBoxAdapter(
          child: Column(children: [
            // ---- Resumen + botón Nuevo ----
            FadeSlideIn(
              index: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: _card(
                  context,
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                            '${s.businesses.length} ${s.businesses.length == 1 ? 'negocio activo' : 'negocios activos'} · Mes',
                            style: TextStyle(fontSize: 13, color: secondary)),
                        const SizedBox(height: 4),
                        AnimatedAmount(activeTotal, style: numStyle(size: 28, weight: FontWeight.w800)),
                      ]),
                    ),
                    PillButton(label: 'Nuevo', icon: CupertinoIcons.add, onTap: () => _open(context)),
                  ]),
                ),
              ),
            ),
            if (s.businesses.isEmpty)
              const EmptyState(
                  icon: CupertinoIcons.briefcase,
                  title: 'Sin negocios',
                  message: 'Crea uno por cada negocio donde te yapean y separa sus ingresos.')
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 4),
                child: Row(children: [
                  Expanded(
                    child: Text('TUS NEGOCIOS',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.4, color: secondary)),
                  ),
                  Text('$assignedCount pagos en total', style: TextStyle(fontSize: 12, color: secondary)),
                ]),
              ),
              for (var i = 0; i < s.businesses.length; i++)
                FadeSlideIn(
                  key: ValueKey('bz${s.businesses[i].id}'),
                  index: i + 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: _businessCard(context, s, s.businesses[i], monthOf[s.businesses[i].id] ?? 0, grand),
                  ),
                ),
              if (looseList.isNotEmpty)
                FadeSlideIn(
                  index: s.businesses.length + 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        s.setFilter(AppState.looseFilter);
                        s.goToTab(1);
                      },
                      child: _card(
                        context,
                        dashed: true,
                        child: Row(children: [
                          const ColorDot(
                              color: CupertinoColors.systemGrey, size: 44, icon: CupertinoIcons.doc_plaintext),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('Sin negocio',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              Text(
                                  'Pagos sin asignar · ${(grand > 0 ? looseMonth / grand * 100 : 0).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                      fontSize: 13, color: CupertinoColors.systemBlue.resolveFrom(context))),
                            ]),
                          ),
                          AnimatedAmount(looseMonth, style: numStyle(size: 16, weight: FontWeight.w800)),
                          const SizedBox(width: 6),
                          Icon(CupertinoIcons.chevron_right, size: 14, color: secondary),
                        ]),
                      ),
                    ),
                  ),
                ),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: deepAccent.resolveFrom(context).withAlpha(24),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(CupertinoIcons.info, size: 18, color: deepAccent.resolveFrom(context)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                        'Toca un negocio para editarlo. Al borrarlo, sus pagos se conservan como «Sin negocio».',
                        style: TextStyle(fontSize: 13)),
                  ),
                ]),
              ),
            ],
          ]),
        ),
        SliverPadding(padding: EdgeInsets.only(bottom: bottomInset(context))),
      ]),
    );
  }

  Widget _businessCard(BuildContext context, AppState s, Business b, double month, double grand) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final color = CupertinoDynamicColor.resolve(businessColor(b), context);
    final pct = grand > 0 ? month / grand : 0.0;
    final count = _monthCount(s.paymentsOf(b.id));
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Dismissible(
        key: ValueKey('biz${b.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          color: CupertinoColors.systemRed,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 22),
          child: const Icon(CupertinoIcons.delete, color: CupertinoColors.white),
        ),
        confirmDismiss: (_) => confirmDestructive(context,
            title: '¿Borrar «${b.name}»?',
            message: 'Sus ${s.paymentsOf(b.id).length} pagos no se borran: quedarán «Sin negocio».',
            action: 'Borrar negocio'),
        onDismissed: (_) => s.deleteBusiness(b),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _open(context, b),
          child: Container(
            color: cardColor(context),
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                ColorDot(color: color, size: 44, icon: CupertinoIcons.briefcase_fill),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('$count ${count == 1 ? 'pago' : 'pagos'} este mes',
                        style: TextStyle(fontSize: 13, color: secondary)),
                  ]),
                ),
                _amountCol(context, month, pct),
                const SizedBox(width: 6),
                Icon(CupertinoIcons.chevron_right, size: 14, color: secondary),
              ]),
              const SizedBox(height: 14),
              _bar(color, pct),
            ]),
          ),
        ),
      ),
    );
  }
}

class BusinessForm extends StatefulWidget {
  final Business? business;
  const BusinessForm({super.key, this.business});
  @override
  State<BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState extends State<BusinessForm> {
  late final _name = TextEditingController(text: widget.business?.name ?? '');
  late int _color = widget.business?.colorIndex ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      await showMessage(context, 'Escribe un nombre', 'Por ejemplo: Bodega Central');
      return;
    }
    final s = AppScope.read(context);
    final b = widget.business;
    await s.saveBusiness(b == null
        ? Business(name: name, colorIndex: _color)
        : b.copyWith(name: name, colorIndex: _color));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.business != null;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: Text(editing ? 'Editar negocio' : 'Nuevo negocio'),
        leading: CupertinoButton(
            padding: EdgeInsets.zero, onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _save,
            child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.w600))),
      ),
      child: SafeArea(
        child: ListView(children: [
          CupertinoFormSection.insetGrouped(
            header: const Text('NOMBRE'),
            children: [
              CupertinoTextFormFieldRow(
                controller: _name,
                placeholder: 'Ej. Bodega Central',
                autofocus: !editing,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
          CupertinoFormSection.insetGrouped(
            header: const Text('COLOR'),
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(spacing: 12, runSpacing: 12, children: [
                  for (var i = 0; i < businessColors.length; i++)
                    Semantics(
                      label: 'Color ${i + 1}',
                      selected: _color == i,
                      button: true,
                      child: GestureDetector(
                        onTap: () => setState(() => _color = i),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: ColorDot(
                              color: businessColors[i],
                              size: 36,
                              icon: _color == i ? CupertinoIcons.check_mark : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}
