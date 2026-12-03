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
