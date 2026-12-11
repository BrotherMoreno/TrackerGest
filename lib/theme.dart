import 'dart:ui' show FontFeature;
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'models/business.dart';

/// Morado Yape en claro; versión más clara en modo oscuro (contraste >= 4.5:1).
const accent = CupertinoDynamicColor.withBrightness(
  color: Color(0xFF742284),
  darkColor: Color(0xFFD9A3E8),
);

final money = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

const businessColors = <Color>[
  CupertinoColors.systemPurple,
  CupertinoColors.systemBlue,
  CupertinoColors.systemOrange,
  CupertinoColors.systemTeal,
  CupertinoColors.systemPink,
  CupertinoColors.systemIndigo,
  CupertinoColors.systemGreen,
];

Color businessColor(Business? b) =>
    b == null ? CupertinoColors.systemGrey : businessColors[b.colorIndex % businessColors.length];

/// Morado profundo para botones y chips activos (y su texto).
const deepAccent = CupertinoDynamicColor.withBrightness(
  color: Color(0xFF5B1070),
  darkColor: Color(0xFFD9A3E8),
);
const onDeepAccent = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFFFFFFF),
  darkColor: Color(0xFF2A0F33),
);

/// Fondo de las pantallas (lavanda muy suave).
const pageBg = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFF5F1F9),
  darkColor: Color(0xFF0E0A12),
);

Color cardColor(BuildContext c) => CupertinoColors.secondarySystemGroupedBackground.resolveFrom(c);

const softShadow = <BoxShadow>[
  BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 4)),
];

final timeFmt = DateFormat('HH:mm');
const monthAbbr = ['ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC'];

/// "HOY · 10 DIC 2026", "AYER · 09 DIC 2026" o "04 DIC 2026".
String dayLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  final base = '${d.day.toString().padLeft(2, '0')} ${monthAbbr[d.month - 1]} ${d.year}';
  if (diff == 0) return 'HOY · $base';
  if (diff == 1) return 'AYER · $base';
  return base;
}

/// Cifras del mismo ancho (los montos quedan alineados).
TextStyle numStyle({double size = 15, FontWeight weight = FontWeight.w700, Color? color}) => TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
