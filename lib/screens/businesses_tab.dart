import 'package:flutter/cupertino.dart';
import '../models/business.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BusinessesTab extends StatelessWidget {
  const BusinessesTab({super.key});

  void _open(BuildContext context, [Business? b]) => Navigator.of(context).push(
        CupertinoPageRoute<void>(fullscreenDialog: true, builder: (_) => BusinessForm(business: b)),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: CustomScrollView(slivers: [
        CupertinoSliverNavigationBar(
          largeTitle: const Text('Negocios'),
          trailing: NavIconButton(
              icon: CupertinoIcons.add_circled, label: 'Nuevo negocio', onPressed: () => _open(context)),
        ),
        SliverToBoxAdapter(
          child: s.businesses.isEmpty
              ? EmptyState(
                  icon: CupertinoIcons.briefcase,
                  title: 'Sin negocios',
                  message: 'Crea uno por cada negocio donde te yapean y separa sus ingresos.',
                  action: CupertinoButton.filled(
                      onPressed: () => _open(context), child: const Text('Crear negocio')))
              : CupertinoListSection.insetGrouped(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  footer: const Text(
                      'Toca un negocio para editarlo. Al borrarlo, sus pagos se conservan como «Sin negocio».'),
                  children: [
                    for (final b in s.businesses)
                      Dismissible(
                        key: ValueKey('biz${b.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: CupertinoColors.systemRed,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(CupertinoIcons.delete, color: CupertinoColors.white),
                        ),
                        confirmDismiss: (_) => confirmDestructive(context,
                            title: '¿Borrar «${b.name}»?',
                            message: 'Sus ${s.paymentsOf(b.id).length} pagos no se borran: quedarán «Sin negocio».',
                            action: 'Borrar negocio'),
                        onDismissed: (_) => s.deleteBusiness(b),
                        child: CupertinoListTile(
                          leading: ColorDot(color: businessColor(b), icon: CupertinoIcons.briefcase_fill),
                          title: Text(b.name),
                          subtitle: Text(
                              '${s.paymentsOf(b.id).length} pagos · Mes ${moneyText(AppState.totalReceived(s.paymentsOf(b.id), Period.month))}'),
                          trailing: const CupertinoListTileChevron(),
                          onTap: () => _open(context, b),
                        ),
                      ),
                  ],
                ),
        ),
      ]),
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
