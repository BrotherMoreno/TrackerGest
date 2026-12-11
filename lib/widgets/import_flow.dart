import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import '../models/business.dart';
import '../state/app_state.dart';
import 'common.dart';

/// Elegir negocio (si hace falta) -> elegir capturas -> OCR -> guardar.
Future<void> importFlow(BuildContext context) async {
  final s = AppScope.read(context);
  if (s.businesses.isEmpty) {
    await showMessage(context, 'Primero crea un negocio', 'Ve a la pestaña Negocios y toca +.');
    return;
  }
  Business? target;
  if (s.businesses.length == 1) {
    target = s.businesses.first;
  } else if (s.filterBusinessId != null && s.filterBusinessId != AppState.looseFilter) {
    target = s.businessById(s.filterBusinessId);
  } else {
    target = await chooseBusiness(context, s.businesses,
        message: '¿A qué negocio pertenecen estas capturas?');
  }
  if (target == null) return;

  final files = await ImagePicker().pickMultiImage();
  if (files.isEmpty) return;
  final msg = await s.importImages(files.map((f) => f.path).toList(), target.id!);
  if (context.mounted) {
    await showMessage(context, 'Importación lista', '$msg\nToca cada pago para revisar los datos.');
  }
}
