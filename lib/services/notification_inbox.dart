import 'dart:convert';
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:shared_preferences/shared_preferences.dart';

class RawNotification {
  final String key;
  final String title;
  final String text;
  final DateTime time;
  const RawNotification({this.key = '', required this.title, required this.text, required this.time});
}

/// Cola de notificaciones de Yape que deja el servicio nativo de Android.
class NotificationInbox {
  static const _prefix = 'yape_n_';

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Lee la cola sin borrarla (se borra con [remove] cuando ya se guardó).
  static Future<List<RawNotification>> peek() async {
    if (!supported) return [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final out = <RawNotification>[];
    for (final k in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      final raw = prefs.getString(k);
      if (raw == null) continue;
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        out.add(RawNotification(
          key: k,
          title: (m['title'] ?? '').toString(),
          text: (m['text'] ?? '').toString(),
          time: DateTime.fromMillisecondsSinceEpoch((m['time'] as num).toInt()),
        ));
      } catch (_) {
        await prefs.remove(k); // registro dañado
      }
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  static Future<void> remove(List<RawNotification> list) async {
    if (!supported || list.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    for (final n in list) {
      if (n.key.isNotEmpty) await prefs.remove(n.key);
    }
  }

  /// Última vez que Android conectó el servicio (null = nunca activado).
  static Future<DateTime?> connectedAt() async {
    if (!supported) return null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final ms = int.tryParse(prefs.getString('yape_listener_connected_at') ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Abre la pantalla de Android «Acceso a notificaciones».
  static Future<void> openSettings() async {
    if (!supported) return;
    final intent = AndroidIntent(action: 'android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS');
    await intent.launch();
  }
}
