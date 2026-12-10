import '../models/yape_payment.dart';

/// Interpreta el texto OCR de una captura (o notificación) de Yape.
/// Pensado para el ruido real del OCR: "s/ 20" en minúscula, hora del celular arriba,
/// la hora del pago con "a. m.", símbolos sueltos y el n.º de operación lejos de su etiqueta.
class YapeParser {
  static const _months = {
    'ene': 1, 'feb': 2, 'mar': 3, 'abr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'ago': 8, 'set': 9, 'sep': 9, 'oct': 10, 'nov': 11, 'dic': 12,
  };

  /// Frases de la interfaz de Yape que NO son un nombre de persona.
  static const _noise = [
    'datos de la transacci', 'destino', 'nro', 'compartir', 'necesito ayuda',
    'más en yape', 'mas en yape', 'te yapearon', 'yapeaste', 'operaci', 'celular',
    'conoce más', 'aplican', 'enviado a', 'yapeo',
  ];

  static const _letters = r'A-Za-zÁÉÍÓÚÑáéíóúñ';

  static YapePayment parse(String text, {String? imagePath}) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final flat = lines.join(' ');
    final lower = flat.toLowerCase();

    final (amount, amountLine) = _amount(lines, flat);
    return YapePayment(
      name: _name(lines, flat, amountLine),
      amount: amount,
      dateTime: _dateTime(lower),
      operation: _operation(lines, flat),
      direction: _direction(lower),
      imagePath: imagePath,
      rawText: text,
    );
  }

  static Direction _direction(String lower) {
    if (RegExp(r'yapeaste|enviaste|yapeo exitoso').hasMatch(lower)) return Direction.sent;
    return Direction.received;
  }

  // ---------------- Monto ----------------
  static const _num = r'(\d{1,3}(?:[.,]\d{3})*(?:[.,]\d{1,2})?|\d+)';

  /// Devuelve (monto, índice de la línea donde se encontró; -1 si no se sabe).
  static (double, int) _amount(List<String> lines, String flat) {
    // "S/ 20", "s/ 20", "S/20", "S/. 20" (mayúscula o minúscula)
    final re = RegExp('(?<![A-Za-z])S\\s*/\\s*\\.?\\s*$_num', caseSensitive: false);
    for (var i = 0; i < lines.length; i++) {
      final m = re.firstMatch(lines[i]);
      if (m != null) return (_toDouble(m.group(1)!), i);
    }
    final m = re.firstMatch(flat);
    if (m != null) return (_toDouble(m.group(1)!), -1);
    // El OCR a veces lee la S como 5 o $: solo si la línea es SOLO el monto.
    final alt = RegExp(r'^[S5$]\s*/\s*\.?\s*(\d+(?:[.,]\d{1,2})?)\s*$', caseSensitive: false);
    for (var i = 0; i < lines.length; i++) {
      final a = alt.firstMatch(lines[i]);
      if (a != null) return (_toDouble(a.group(1)!), i);
    }
    return (0.0, -1);
  }

  static double _toDouble(String raw) {
    var s = raw;
    final lastSep = s.lastIndexOf(RegExp(r'[.,]'));
    if (lastSep != -1 && s.length - lastSep - 1 <= 2) {
      final intPart = s.substring(0, lastSep).replaceAll(RegExp(r'[.,]'), '');
      s = '$intPart.${s.substring(lastSep + 1)}';
    } else {
      s = s.replaceAll(RegExp(r'[.,]'), '');
    }
    return double.tryParse(s) ?? 0;
  }

  // ---------------- Operación ----------------
  static String? _operation(List<String> lines, String flat) {
    final m = RegExp(r'(?:operaci[oó]n|nro\.?|n[uú]mero)\D{0,20}(\d{5,})', caseSensitive: false)
        .firstMatch(flat);
    if (m != null) return m.group(1);
    // El OCR suele dejar el número suelto, lejos de "Nro. de operación".
    for (final l in lines) {
      if (RegExp(r'^\d{5,10}$').hasMatch(l)) return l;
    }
    return null;
  }

  // ---------------- Nombre ----------------
  static bool _looksLikeName(String l) {
    final low = l.toLowerCase().trim();
    if (low == 'yape' || low == 'x') return false;
    for (final n in _noise) {
      if (low.contains(n)) return false;
    }
    final letters = RegExp('[$_letters]').allMatches(l).length;
    final digits = RegExp(r'\d').allMatches(l).length;
    if (letters < 3 || digits > 2) return false;
    if (RegExp(r'(?<![A-Za-z])S\s*/', caseSensitive: false).hasMatch(l)) return false;
    return true;
  }

  static String _clean(String n) {
    var s = n.replaceAll(RegExp('^[^$_letters]+'), '').replaceAll(RegExp(r'[\s:|]+$'), '');
    s = s.replaceFirst(RegExp(r'^[A-Z]{2,6}\s*-\s*'), ''); // prefijo tipo "BNAC - "
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _name(List<String> lines, String flat, int amountLine) {
    // 1) Notificación: "JUAN PEREZ te envió un pago por S/ 25"
    final m = RegExp(
            '([$_letters][$_letters\\.\\* ]{2,40}?)\\s+te\\s+(?:envi[oó]|yape[oó]|ha\\s+enviado)',
            caseSensitive: false)
        .firstMatch(flat);
    if (m != null) {
      final n = _clean(m
          .group(1)!
          .replaceAll(RegExp(r'^(yape!?|¡?te yapearon!?)\s*', caseSensitive: false), ''));
      if (n.isNotEmpty) return n;
    }
    // 2) Etiquetas claras: "Enviado a" / "Yapeaste a"
    for (var i = 0; i < lines.length; i++) {
      final low = lines[i].toLowerCase();
      if (low.contains('enviado a') || low.contains('yapeaste a')) {
        for (var j = i + 1; j < lines.length && j < i + 3; j++) {
          if (_looksLikeName(lines[j])) return _clean(lines[j]);
        }
      }
    }
    // 3) Captura de "¡Te yapearon!": el nombre va justo debajo del monto
    if (amountLine >= 0) {
      for (var j = amountLine + 1; j < lines.length && j < amountLine + 4; j++) {
        if (_looksLikeName(lines[j])) {
          final n = _clean(lines[j]);
          if (n.isNotEmpty) return n;
        }
      }
      if (amountLine > 0 && _looksLikeName(lines[amountLine - 1])) {
        final n = _clean(lines[amountLine - 1]);
        if (n.isNotEmpty) return n;
      }
    }
    return 'Sin nombre';
  }

  // ---------------- Fecha y hora ----------------
  /// Usa la hora DEL PAGO (la que lleva "a. m."/"p. m." o va pegada a la fecha),
  /// nunca la hora del reloj del celular que sale arriba en la captura.
  static DateTime _dateTime(String lower) {
    final now = DateTime.now();
    int? y, mo, d;
    var dateEnd = -1;

    for (final a in RegExp(r'(\d{1,2})\s*(?:de\s+)?([a-z]{3})[a-z]*\.?\s*(?:de\s+)?(\d{4})')
        .allMatches(lower)) {
      final month = _months[a.group(2)];
      if (month != null) {
        d = int.parse(a.group(1)!);
        mo = month;
        y = int.parse(a.group(3)!);
        dateEnd = a.end;
        break;
      }
    }
    if (y == null) {
      final b = RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{4})').firstMatch(lower);
      if (b != null) {
        d = int.parse(b.group(1)!);
        mo = int.parse(b.group(2)!);
        y = int.parse(b.group(3)!);
        dateEnd = b.end;
      }
    }

    final times = RegExp(
            r'(\d{1,2}):(\d{2})\s*(a\.?\s?m\.?|p\.?\s?m\.?)?(?![a-záéíóúñ])')
        .allMatches(lower)
        .where((t) => int.parse(t.group(1)!) <= 23 && int.parse(t.group(2)!) <= 59)
        .toList();

    RegExpMatch? pick;
    for (final t in times) {
      if (t.group(3) != null) {
        pick = t; // la hora con a. m./p. m. es la del pago
        break;
      }
    }
    if (pick == null && dateEnd >= 0) {
      for (final t in times) {
        if (t.start >= dateEnd && t.start - dateEnd < 30) {
          pick = t; // hora pegada a la fecha
          break;
        }
      }
    }

    var h = 0, mi = 0;
    if (pick != null) {
      h = int.parse(pick.group(1)!);
      mi = int.parse(pick.group(2)!);
      final ap = pick.group(3)?.replaceAll(RegExp(r'[\s.]'), '');
      if (ap == 'pm' && h < 12) h += 12;
      if (ap == 'am' && h == 12) h = 0;
    }
    try {
      if (y != null) return DateTime(y, mo!, d!, h, mi);
      if (pick != null) return DateTime(now.year, now.month, now.day, h, mi);
    } catch (_) {}
    return now; // sin fecha ni hora del pago: usa el momento de importar
  }
}
