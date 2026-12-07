import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_inbox.dart';

class SharedImage {
  final String key;
  final String path;
  const SharedImage(this.key, this.path);
}

/// Imágenes que llegaron con «Compartir → Yape Tracker» (las deja ShareReceiverActivity).
class ShareInbox {
  static const _prefix = 'yape_share_';

  static bool get supported => NotificationInbox.supported;

  static Future<List<SharedImage>> peek() async {
    if (!supported) return [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final out = <SharedImage>[];
    for (final k in prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      final path = prefs.getString(k);
      if (path != null && File(path).existsSync()) {
        out.add(SharedImage(k, path));
      } else {
        await prefs.remove(k);
      }
    }
    out.sort((a, b) => a.key.compareTo(b.key));
    return out;
  }

  /// Borra las claves y los archivos temporales.
  static Future<void> remove(List<SharedImage> items) async {
    if (!supported) return;
    final prefs = await SharedPreferences.getInstance();
    for (final i in items) {
      await prefs.remove(i.key);
      try {
        File(i.path).deleteSync();
      } catch (_) {}
    }
  }
}
