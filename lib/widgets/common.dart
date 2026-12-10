import 'package:flutter/cupertino.dart';
import '../models/business.dart';
import '../theme.dart';

Future<void> showMessage(BuildContext context, String title, [String? message]) =>
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          CupertinoDialogAction(
              isDefaultAction: true, onPressed: () => Navigator.pop(ctx), child: const Text('OK'))
        ],
      ),
    );

/// Hoja de confirmación para acciones destructivas (opción en rojo + Cancelar).
Future<bool> confirmDestructive(BuildContext context,
    {required String title, String? message, required String action}) async {
  final r = await showCupertinoModalPopup<bool>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(title),
      message: message == null ? null : Text(message),
      actions: [
        CupertinoActionSheetAction(
            isDestructiveAction: true, onPressed: () => Navigator.pop(ctx, true), child: Text(action))
      ],
      cancelButton:
          CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
    ),
  );
  return r ?? false;
}

/// Hoja para elegir un negocio. Devuelve [allBusinesses] si se elige "Todos".
Future<Business?> chooseBusiness(BuildContext context, List<Business> list,
    {bool includeAll = false, String? message}) {
  return showCupertinoModalPopup<Business>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: const Text('Elige un negocio'),
      message: message == null ? null : Text(message),
      actions: [
        if (includeAll)
          CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(ctx, allBusinesses), child: const Text('Todos los negocios')),
        for (final b in list)
          CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx, b), child: Text(b.name)),
      ],
      cancelButton:
          CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
    ),
  );
}

/// Botón de barra de navegación con área táctil de 44 x 44.
class NavIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const NavIconButton({super.key, required this.icon, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        button: true,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 26)),
        ),
      );
}

class ColorDot extends StatelessWidget {
  final Color color;
  final double size;
  final IconData? icon;
  const ColorDot({super.key, required this.color, this.size = 32, this.icon});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: icon == null ? null : Icon(icon, size: size * 0.55, color: CupertinoColors.white),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 48, 32, 24),
        child: Column(children: [
          Icon(icon, size: 48, color: CupertinoColors.secondaryLabel.resolveFrom(context)),
          const SizedBox(height: 12),
          Text(title, style: CupertinoTheme.of(context).textTheme.navTitleTextStyle, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: CupertinoColors.secondaryLabel.resolveFrom(context))),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ]),
      );
}

/// Logo de TrackerGest (assets/logo.png).
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.asset('assets/logo.png',
            width: size, height: size, semanticLabel: 'Logo de TrackerGest'),
      );
}

String moneyText(double v) => money.format(v);
