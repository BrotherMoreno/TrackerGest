import 'dart:io';
import 'package:flutter/cupertino.dart';
import '../models/yape_payment.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Hoja modal: Cancelar a la izquierda, Guardar a la derecha.
class PaymentForm extends StatefulWidget {
  final YapePayment payment;
  const PaymentForm({super.key, required this.payment});
  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  late final _name = TextEditingController(text: widget.payment.name);
  late final _amount = TextEditingController(text: widget.payment.amount.toStringAsFixed(2));
  late Direction _dir = widget.payment.direction;
  late DateTime _date = widget.payment.dateTime;
  late int? _businessId = widget.payment.businessId;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _pickDate() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 320,
        color: CupertinoColors.systemBackground.resolveFrom(ctx),
        child: SafeArea(
          top: false,
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: CupertinoButton(child: const Text('Listo'), onPressed: () => Navigator.pop(ctx)),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.dateAndTime,
                initialDateTime: _date,
                use24hFormat: true,
                onDateTimeChanged: (d) => setState(() => _date = d),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickBusiness() async {
    final s = AppScope.read(context);
    final b = await chooseBusiness(context, s.businesses);
    if (b != null) setState(() => _businessId = b.id);
  }

  Future<void> _save() async {
    final s = AppScope.read(context);
    final amount = double.tryParse(_amount.text.replaceAll(',', '.'));
    if (amount == null) {
      await showMessage(context, 'Monto no válido', 'Escribe un número, por ejemplo 25.50');
      return;
    }
    final name = _name.text.trim().isEmpty ? 'Sin nombre' : _name.text.trim();
    await s.updatePayment(widget.payment.copyWith(
      name: name,
      amount: amount,
      dateTime: _date,
      direction: _dir,
      businessId: _businessId,
      clearBusiness: _businessId == null,
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = widget.payment;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Editar pago'),
        leading: CupertinoButton(
            padding: EdgeInsets.zero, onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _save,
            child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.w600))),
      ),
      child: SafeArea(
        child: ListView(children: [
          if (p.imagePath != null && File(p.imagePath!).existsSync())
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(p.imagePath!),
                    height: 200, fit: BoxFit.contain, semanticLabel: 'Captura original del pago'),
              ),
            ),
          CupertinoFormSection.insetGrouped(
            header: const Text('DATOS DEL PAGO'),
            children: [
              CupertinoTextFormFieldRow(
                prefix: const Text('Nombre'),
                controller: _name,
                placeholder: 'Quién pagó',
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('Monto'),
                controller: _amount,
                placeholder: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
              ),
              CupertinoFormRow(
                prefix: const Text('Fecha'),
                child: CupertinoButton(
                    padding: EdgeInsets.zero, onPressed: _pickDate, child: Text(dateFmt.format(_date))),
              ),
              if (s.businesses.isNotEmpty)
                CupertinoFormRow(
                  prefix: const Text('Negocio'),
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _pickBusiness,
                    child: Text(s.businessById(_businessId)?.name ?? 'Sin negocio'),
                  ),
                ),
              if (p.operation != null && p.operation!.isNotEmpty)
                CupertinoFormRow(prefix: const Text('N.º operación'), child: Text(p.operation!)),
            ],
          ),
          if (p.rawText.isNotEmpty)
            CupertinoFormSection.insetGrouped(
              header: const Text('TEXTO LEÍDO DE LA CAPTURA'),
              footer: const Text('Si el monto o el nombre salen mal, corrígelos arriba.'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(p.rawText, style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: CupertinoSlidingSegmentedControl<Direction>(
              groupValue: _dir,
              children: const {
                Direction.received: Padding(padding: EdgeInsets.all(8), child: Text('Recibido')),
                Direction.sent: Padding(padding: EdgeInsets.all(8), child: Text('Enviado')),
              },
              onValueChanged: (v) => setState(() => _dir = v ?? _dir),
            ),
          ),
        ]),
      ),
    );
  }
}
