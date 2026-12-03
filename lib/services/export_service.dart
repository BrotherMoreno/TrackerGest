import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/business.dart';
import '../models/yape_payment.dart';

class ExportService {
  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm');

  static CellStyle get _header => CellStyle(
        bold: true,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: ExcelColor.fromHexString('#742284'),
      );

  static String _type(YapePayment x) => x.direction == Direction.received ? 'Recibido' : 'Enviado';

  static double _received(Iterable<YapePayment> l) =>
      l.where((x) => x.direction == Direction.received).fold(0.0, (s, x) => s + x.amount);

  static String _sheetName(String raw, Set<String> used) {
    var base = raw.replaceAll(RegExp(r'[\[\]:*?/\\]'), '').trim();
    if (base.isEmpty) base = 'Negocio';
    if (base.length > 28) base = base.substring(0, 28);
    var name = base, i = 2;
    while (used.contains(name.toLowerCase())) {
      name = '$base $i';
      i++;
    }
    used.add(name.toLowerCase());
    return name;
  }

  static void _writeHeader(Sheet sheet, List<String> cols) {
    sheet.appendRow(cols.map((c) => TextCellValue(c)).toList());
    for (var c = 0; c < cols.length; c++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).cellStyle = _header;
      sheet.setColumnWidth(c, c == 1 ? 28 : 18);
    }
  }

  /// Genera el .xlsx y abre la hoja de compartir (Guardar en archivos, Drive, WhatsApp...).
  /// [only] = null exporta todos los negocios (una hoja por negocio + "Todos").
  static Future<void> exportExcel({
    required List<YapePayment> payments,
    required List<Business> businesses,
    Business? only,
  }) async {
    if (kIsWeb) {
      throw Exception('La exportación a Excel funciona en la app Android (no en el modo demo web).');
    }
    final excel = Excel.createExcel();
    final used = <String>{'resumen', 'todos'};
    excel.rename(excel.getDefaultSheet()!, 'Resumen');

    final targets = only != null ? [only] : businesses;
    final loose = only == null ? payments.where((x) => x.businessId == null).toList() : <YapePayment>[];

    // --- Resumen ---
    final res = excel['Resumen'];
    _writeHeader(res, ['Negocio', 'Pagos', 'Total recibido (S/)']);
    double grand = 0;
    var count = 0;
    void addSummary(String name, List<YapePayment> l) {
      final t = _received(l);
      grand += t;
      count += l.length;
      res.appendRow([TextCellValue(name), IntCellValue(l.length), DoubleCellValue(t)]);
    }

    for (final b in targets) {
      addSummary(b.name, payments.where((x) => x.businessId == b.id).toList());
    }
    if (loose.isNotEmpty) addSummary('Sin negocio', loose);
    res.appendRow([TextCellValue('TOTAL'), IntCellValue(count), DoubleCellValue(grand)]);
    res.appendRow([TextCellValue('Generado'), TextCellValue(_dateFmt.format(DateTime.now()))]);

    // --- Una hoja por negocio ---
    void businessSheet(String title, List<YapePayment> list) {
      final sheet = excel[_sheetName(title, used)];
      _writeHeader(sheet, ['Fecha', 'Nombre', 'Tipo', 'Monto (S/)', 'N.º operación']);
      final sorted = [...list]..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      for (final x in sorted) {
        sheet.appendRow([
          TextCellValue(_dateFmt.format(x.dateTime)),
          TextCellValue(x.name),
          TextCellValue(_type(x)),
          DoubleCellValue(x.amount),
          TextCellValue(x.operation ?? ''),
        ]);
      }
      sheet.appendRow([TextCellValue('')]);
      sheet.appendRow([
        TextCellValue('TOTAL RECIBIDO'),
        TextCellValue(''),
        TextCellValue(''),
        DoubleCellValue(_received(list)),
      ]);
    }

    for (final b in targets) {
      businessSheet(b.name, payments.where((x) => x.businessId == b.id).toList());
    }
    if (loose.isNotEmpty) businessSheet('Sin negocio', loose);

    // --- Hoja "Todos" (solo cuando se exporta todo) ---
    if (only == null) {
      final all = excel['Todos'];
      _writeHeader(all, ['Fecha', 'Nombre', 'Negocio', 'Tipo', 'Monto (S/)', 'N.º operación']);
      final sorted = [...payments]..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      for (final x in sorted) {
        final bn = businesses.where((b) => b.id == x.businessId);
        all.appendRow([
          TextCellValue(_dateFmt.format(x.dateTime)),
          TextCellValue(x.name),
          TextCellValue(bn.isEmpty ? 'Sin negocio' : bn.first.name),
          TextCellValue(_type(x)),
          DoubleCellValue(x.amount),
          TextCellValue(x.operation ?? ''),
        ]);
      }
    }

    final bytes = excel.save();
    if (bytes == null) throw Exception('No se pudo generar el archivo Excel');
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final slug = only == null
        ? 'todos'
        : only.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final file = File(p.join(dir.path, 'yape_${slug}_$stamp.xlsx'))..writeAsBytesSync(bytes);
    await Share.shareXFiles([
      XFile(file.path,
          mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')
    ], subject: 'Yape Tracker - ${only?.name ?? 'todos los negocios'}');
  }

  static String csv(List<YapePayment> payments, List<Business> businesses) {
    String q(String s) => '"${s.replaceAll('"', '""')}"';
    final b = StringBuffer('fecha,nombre,negocio,monto,tipo,operacion\n');
    for (final x in payments) {
      final bn = businesses.where((e) => e.id == x.businessId);
      b.writeln([
        x.dateTime.toIso8601String(),
        q(x.name),
        q(bn.isEmpty ? 'Sin negocio' : bn.first.name),
        x.amount,
        x.direction.name,
        x.operation ?? '',
      ].join(','));
    }
    return b.toString();
  }
}
