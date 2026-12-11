import 'package:flutter/cupertino.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'splash_gate.dart';

/// Elegir el estilo de la pantalla de carga (al tocar se elige y se muestra una vista previa).
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  static const names = ['Clásico', 'Barras', 'Pulso', 'Saludo', 'Billete'];
  static const _desc = [
    'Logo con rebote y barra de progreso',
    'Las barras del logo crecen una a una',
    'Ondas suaves alrededor del logo',
    'Buenos días y lo que recibiste hoy',
    'Un billete que se dibuja y se arma solo',
  ];
  static const _icons = [
    CupertinoIcons.star,
    CupertinoIcons.chart_bar_alt_fill,
    CupertinoIcons.dot_radiowaves_left_right,
    CupertinoIcons.sun_max,
    CupertinoIcons.money_dollar_circle,
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return CupertinoPageScaffold(
      backgroundColor: pageBg,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Pantalla de carga'),
        previousPageTitle: 'Ajustes',
      ),
      child: SafeArea(
        child: ListView(children: [
          CupertinoListSection.insetGrouped(
            footer: const Text('Toca una opción para elegirla y ver cómo se ve.'),
            children: [
              for (var i = 0; i < names.length; i++)
                CupertinoListTile(
                  leading: Icon(_icons[i], color: deepAccent.resolveFrom(context)),
                  title: Text(names[i]),
                  subtitle: Text(_desc[i]),
                  trailing: s.splashStyle == i
                      ? Icon(CupertinoIcons.checkmark_alt, color: deepAccent.resolveFrom(context))
                      : null,
                  onTap: () async {
                    await s.setSplashStyle(i);
                    if (!context.mounted) return;
                    await Navigator.of(context).push(
                      CupertinoPageRoute<void>(fullscreenDialog: true, builder: (_) => SplashPreview(style: i)),
                    );
                  },
                ),
            ],
          ),
        ]),
      ),
    );
  }
}
