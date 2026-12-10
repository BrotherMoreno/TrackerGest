import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/yape_payment.dart';
import 'yape_parser.dart';

class OcrService {
  TextRecognizer? _recognizer;

  /// Android: copia la imagen, hace OCR y parsea.
  /// Si el OCR falla NO se pierde la captura: devuelve un pago "Sin leer" con la imagen
  /// (rawText empieza con "ERROR:") para que el usuario lo complete a mano.
  /// Web (demo): no hay OCR; genera un pago de ejemplo para ver la interfaz.
  Future<YapePayment> process(String sourcePath) async {
    if (kIsWeb) {
      final r = Random();
      const names = ['SOFIA QUISPE R.', 'PEDRO DIAZ L.', 'ROSA HUAMAN C.', 'LUIS VEGA M.'];
      final text = '¡Te yapearon!\n${names[r.nextInt(names.length)]} te envió un pago\n'
          'S/ ${(10 + r.nextInt(150)).toStringAsFixed(2)}\n'
          'Nro. de operación ${10000000 + r.nextInt(89999999)}';
      return YapeParser.parse(text);
    }
    final dir = await getApplicationDocumentsDirectory();
    final imgDir = Directory(p.join(dir.path, 'capturas'))..createSync(recursive: true);
    final dest = p.join(imgDir.path,
        '${DateTime.now().microsecondsSinceEpoch}${p.extension(sourcePath)}');
    await File(sourcePath).copy(dest);

    try {
      _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
      final result = await _recognizer!.processImage(InputImage.fromFilePath(dest));
      return YapeParser.parse(result.text, imagePath: dest);
    } catch (e) {
      return YapePayment(
        name: 'Sin leer',
        amount: 0,
        dateTime: DateTime.now(),
        imagePath: dest,
        rawText: 'ERROR: $e',
      );
    }
  }

  void dispose() => _recognizer?.close();
}
