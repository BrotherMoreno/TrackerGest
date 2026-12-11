import 'dart:ui' show ImageFilter;
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

/// Barra flotante con cristal esmerilado (blur), borde fino y sombra suave.
class FloatingTabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const FloatingTabBar({super.key, required this.index, required this.onTap});

  static const _items = <(IconData, IconData, String)>[
    (CupertinoIcons.chart_pie, CupertinoIcons.chart_pie_fill, 'Resumen'),
    (CupertinoIcons.list_bullet, CupertinoIcons.list_bullet, 'Pagos'),
    (CupertinoIcons.briefcase, CupertinoIcons.briefcase_fill, 'Negocios'),
    (CupertinoIcons.gear, CupertinoIcons.gear_solid, 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final glass = dark ? const Color(0xB31C1C1E) : const Color(0xB8FFFFFF);
    final edge = dark ? const Color(0x33FFFFFF) : const Color(0x66FFFFFF);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, (bottom > 10 ? bottom : 10) + 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: const [
            BoxShadow(color: Color(0x1F000000), blurRadius: 26, offset: Offset(0, 10)),
            BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 66,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: glass,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: edge, width: 0.8),
              ),
              child: Row(children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: _TabItem(
                      icon: _items[i].$1,
                      activeIcon: _items[i].$2,
                      label: _items[i].$3,
                      selected: i == index,
                      onTap: () {
                        if (i != index) HapticFeedback.selectionClick();
                        onTap(i);
                      },
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brand = deepAccent.resolveFrom(context);
    final idle = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? brand.withAlpha(34) : const Color(0x00000000),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              child: Icon(selected ? activeIcon : icon, size: 24, color: selected ? brand : idle),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? brand : idle)),
          ]),
        ),
      ),
    );
  }
}
