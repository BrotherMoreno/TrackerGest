import '../models/yape_payment.dart';

/// Interpreta el texto OCR de una captura de Yape.
/// Es heurístico: Yape cambia su diseño, por eso el usuario puede editar el resultado.
class YapeParser {
  static const _months = {
    'ene': 1, 'feb': 2, 'mar': 3, 'abr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'ago': 8, 'set': 9, 'sep': 9, 'oct': 10, 'nov': 11, 'dic': 12,
  };

  static YapePayment parse(String text, {String? imagePath}) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final flat = lines.join(' ');
    final lower = flat.toLowerCase();

    final direction = _direction(lower);
    return YapePayment(
      name: _name(lines, flat),
      amount: _amount(flat),
      dateTime: _dateTime(lower),
      operation: _operation(flat),
      direction: direction,
      imagePath: imagePath,
      rawText: text,
    );
  }

  static Direction _direction(String lower) {
    if (lower.contains('yapeaste') ||
        lower.contains('enviaste') ||
        lower.contains('yapeo exitoso')) {
      return Direction.sent;
    }
    return Direction.received;
  }

  static double _amount(String flat) {
    final m = RegExp(r'S\s*/\s*\.?\s*(\d{1,3}(?:[.,]\d{3})*(?:[.,]\d{1,2})?|\d+)')
        .firstMatch(flat);
    if (m == null) return 0;
    var s = m.group(1)!;
    final lastSep = s.lastIndexOf(RegExp(r'[.,]'));
    if (lastSep != -1 && s.length - lastSep - 1 <= 2) {
      final intPart = s.substring(0, lastSep).replaceAll(RegExp(r'[.,]'), '');
      s = '$intPart.${s.substring(lastSep + 1)}';
    } else {
      s = s.replaceAll(RegExp(r'[.,]'), '');
    }
    return double.tryParse(s) ?? 0;
  }

  static String? _operation(String flat) {
    final m = RegExp(r'(?:operaci[oó]n|nro\.?|n[uú]mero)\D{0,20}(\d{6,})',
            caseSensitive: false)
        .firstMatch(flat);
    return m?.group(1);
  }

  static String _name(List<String> lines, String flat) {
    final m = RegExp(
            r'([A-ZÁÉÍÓÚÑa-záéíóúñ][A-Za-zÁÉÍÓÚÑáéíóúñ\.\* ]{2,40}?)\s+te\s+(?:envi[oó]|yape[oó]|ha\s+enviado)',
            caseSensitive: false)
        .firstMatch(flat);
    if (m != null) {
      final n = m.group(1)!.trim();
      return n.replaceAll(RegExp(r'^(yape!?|¡?te yapearon!?)\s*', caseSensitive: false), '').trim();
    }
    for (var i = 0; i < lines.length; i++) {
      final l = lines[i].toLowerCase();
      if ((l.contains('enviado a') || l.contains('destino') || l.contains('te yapearon') ||
              l.contains('yapeaste a')) &&
          i + 1 < lines.length) {
        final next = lines[i + 1];
        if (!RegExp(r'S\s*/|\d{4,}').hasMatch(next)) return next;
      }
    }
    for (var i = 0; i < lines.length; i++) {
      if (RegExp(r'S\s*/').hasMatch(lines[i]) && i > 0) {
        final prev = lines[i - 1];
        if (RegExp(r'^[A-Za-zÁÉÍÓÚÑáéíóúñ\.\* ]{3,40}$').hasMatch(prev)) return prev;
      }
    }
    return 'Sin nombre';
  }

  static DateTime _dateTime(String lower) {
    var y = DateTime.now().year, mo = DateTime.now().month, d = DateTime.now().day;
    var found = false;

    final a = RegExp(r'(\d{1,2})\s*(?:de\s+)?([a-z]{3})[a-z]*\.?\s*(?:de\s+)?(\d{4})').firstMatch(lower);
    if (a != null && _months.containsKey(a.group(2))) {
      d = int.parse(a.group(1)!);
      mo = _months[a.group(2)]!;
      y = int.parse(a.group(3)!);
      found = true;
    } else {
      final b = RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{4})').firstMatch(lower);
      if (b != null) {
        d = int.parse(b.group(1)!);
        mo = int.parse(b.group(2)!);
        y = int.parse(b.group(3)!);
        found = true;
      }
    }

    var h = 0, mi = 0;
    final t = RegExp(r'(\d{1,2}):(\d{2})\s*(a\.?\s?m\.?|p\.?\s?m\.?)?').firstMatch(lower);
    if (t != null) {
      h = int.parse(t.group(1)!);
      mi = int.parse(t.group(2)!);
      final ap = t.group(3)?.replaceAll(RegExp(r'[\s.]'), '');
      if (ap == 'pm' && h < 12) h += 12;
      if (ap == 'am' && h == 12) h = 0;
    } else if (!found) {
      return DateTime.now();
    }
    try {
      return DateTime(y, mo, d, h, mi);
    } catch (_) {
      return DateTime.now();
    }
  }
}
