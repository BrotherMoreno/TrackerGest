import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business.dart';
import '../models/yape_payment.dart';
import '../services/db.dart';
import '../services/notification_inbox.dart';
import '../services/ocr_service.dart';
import '../services/share_inbox.dart';
import '../services/yape_parser.dart';

enum Period { today, month, all }

class AppState extends ChangeNotifier {
  AppState({this.splashStyle = 0});

  /// Valor especial del filtro: pagos sin negocio asignado.
  static const looseFilter = -1;

  final _ocr = OcrService();
  int tabIndex = 0; // pestaña activa de la barra flotante
  int splashStyle; // estilo de pantalla de carga (0-3)
  List<YapePayment> payments = [];
  List<Business> businesses = [];
  int? filterBusinessId; // null = todos
  int? autoBusinessId; // negocio para pagos detectados por notificación
  int autoDetected = 0; // pagos detectados en esta sesión
  List<SharedImage> sharedQueue = []; // capturas recibidas con «Compartir»
  final Set<String> _sharedBusy = {};
  bool busy = false;
  bool loaded = false;
  String? error; // si algo falla al iniciar, se muestra en pantalla

  Future<void> load() async {
    try {
      payments = await AppDb.instance.allPayments();
      businesses = await AppDb.instance.allBusinesses();
      if (filterBusinessId != null &&
          filterBusinessId != looseFilter &&
          businesses.every((b) => b.id != filterBusinessId)) {
        filterBusinessId = null;
      }
      final prefs = await SharedPreferences.getInstance();
      splashStyle = prefs.getInt('splash_style') ?? splashStyle;
      autoBusinessId = prefs.getInt('auto_business_id');
      if (autoBusinessId != null && businesses.every((b) => b.id != autoBusinessId)) {
        autoBusinessId = null;
      }
      error = null;
    } catch (e, st) {
      error = '$e\n\n$st';
    }
    loaded = true;
    notifyListeners();
  }

  Business? businessById(int? id) {
    for (final b in businesses) {
      if (b.id == id) return b;
    }
    return null;
  }

  List<YapePayment> paymentsOf(int? businessId) =>
      payments.where((p) => p.businessId == businessId).toList();

  List<YapePayment> get visible => filterBusinessId == null
      ? payments
      : paymentsOf(filterBusinessId == looseFilter ? null : filterBusinessId);

  void goToTab(int i) {
    if (tabIndex == i) return;
    tabIndex = i;
    notifyListeners();
  }

  Future<void> setSplashStyle(int style) async {
    splashStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('splash_style', style);
  }

  static double totalReceived(Iterable<YapePayment> list, Period period) {
    final now = DateTime.now();
    bool inPeriod(DateTime d) {
      switch (period) {
        case Period.today:
          return d.year == now.year && d.month == now.month && d.day == now.day;
        case Period.month:
          return d.year == now.year && d.month == now.month;
        case Period.all:
          return true;
      }
    }

    return list
        .where((p) => p.direction == Direction.received && inPeriod(p.dateTime))
        .fold(0.0, (s, p) => s + p.amount);
  }

  void setFilter(int? businessId) {
    filterBusinessId = businessId;
    notifyListeners();
  }

  // ---- Pagos desde capturas ----
  Future<String> importImages(List<String> paths, int businessId) async {
    busy = true;
    notifyListeners();
    var added = 0, dup = 0, failed = 0, review = 0;
    String? firstError;
    final seen = [...payments];
    for (final path in paths) {
      try {
        final pay = (await _ocr.process(path)).copyWith(businessId: businessId);
        final ocrFailed = pay.rawText.startsWith('ERROR:');
        if (ocrFailed) firstError ??= pay.rawText;
        // Misma captura importada otra vez (aunque no se haya leído el n.º de operación)
        final sameContent = pay.amount > 0 &&
            pay.name != 'Sin nombre' &&
            seen.any((x) =>
                x.amount == pay.amount &&
                x.name.toLowerCase() == pay.name.toLowerCase() &&
                x.dateTime.difference(pay.dateTime).abs() < const Duration(minutes: 1));
        if (sameContent) {
          dup++;
          _deleteFile(pay.imagePath);
          continue;
        }
        if (await AppDb.instance.insertPayment(pay)) {
          seen.add(pay);
          added++;
          if (ocrFailed || pay.amount <= 0) review++;
        } else {
          dup++;
          _deleteFile(pay.imagePath);
        }
      } catch (e) {
        failed++;
        firstError ??= 'ERROR: $e';
      }
    }
    await load();
    busy = false;
    notifyListeners();
    final name = businessById(businessId)?.name ?? 'el negocio';
    return '$added agregadas a «$name»'
        '${review > 0 ? ' ($review sin monto leído: tócalas para completarlas)' : ''}'
        '${dup > 0 ? ', $dup repetidas omitidas' : ''}'
        '${failed > 0 ? ', $failed no se pudieron guardar' : ''}.'
        '${firstError != null ? '\n\nDetalle técnico: $firstError' : ''}';
  }

  // ---- Pagos desde notificaciones de Yape ----
  /// Guarda como pagos las notificaciones recibidas. Devuelve cuántos pagos nuevos hubo.
  Future<int> ingest(List<RawNotification> list) async {
    if (!loaded || list.isEmpty) return 0;
    final seen = [...payments];
    var added = 0;
    for (final n in list) {
      final parsed = YapeParser.parse('${n.title}\n${n.text}');
      if (parsed.amount <= 0) continue;
      final dup = seen.any((x) =>
          x.name.toLowerCase() == parsed.name.toLowerCase() &&
          x.amount == parsed.amount &&
          x.dateTime.difference(n.time).abs() < const Duration(minutes: 3));
      if (dup) continue;
      int? biz = autoBusinessId;
      if (biz == null && businesses.length == 1) biz = businesses.first.id;
      final pay = parsed.copyWith(dateTime: n.time, businessId: biz);
      if (await AppDb.instance.insertPayment(pay)) {
        seen.add(pay);
        added++;
      }
    }
    if (added > 0) {
      autoDetected += added;
      await load();
    }
    return added;
  }

  /// Lee la cola que deja el servicio de Android y la guarda (no hace nada en web).
  Future<int> processNotifications() async {
    if (!loaded || !NotificationInbox.supported) return 0;
    final list = await NotificationInbox.peek();
    if (list.isEmpty) return 0;
    final added = await ingest(list);
    await NotificationInbox.remove(list);
    return added;
  }

  /// Revisa notificaciones y capturas compartidas pendientes.
  Future<void> poll() async {
    await processNotifications();
    await checkShared();
  }

  // ---- Capturas recibidas con «Compartir → TrackerGest» ----
  Future<void> checkShared() async {
    if (!loaded || !ShareInbox.supported) return;
    final items = await ShareInbox.peek();
    final known = sharedQueue.map((e) => e.key).toSet();
    final fresh = items.where((e) => !known.contains(e.key) && !_sharedBusy.contains(e.key)).toList();
    if (fresh.isEmpty) return;
    sharedQueue = [...sharedQueue, ...fresh];
    notifyListeners();
  }

  /// Importa las capturas compartidas al negocio elegido.
  Future<String> importShared(int businessId) async {
    final items = [...sharedQueue];
    _sharedBusy.addAll(items.map((e) => e.key));
    sharedQueue = [];
    notifyListeners();
    final msg = await importImages(items.map((e) => e.path).toList(), businessId);
    await ShareInbox.remove(items);
    _sharedBusy.removeAll(items.map((e) => e.key));
    return msg;
  }

  Future<void> discardShared() async {
    final items = [...sharedQueue];
    _sharedBusy.addAll(items.map((e) => e.key));
    sharedQueue = [];
    notifyListeners();
    await ShareInbox.remove(items);
    _sharedBusy.removeAll(items.map((e) => e.key));
  }

  Future<void> setAutoBusiness(int? id) async {
    autoBusinessId = id;
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove('auto_business_id');
    } else {
      await prefs.setInt('auto_business_id', id);
    }
    notifyListeners();
  }

  Future<void> updatePayment(YapePayment x) async {
    await AppDb.instance.updatePayment(x);
    await load();
  }

  Future<void> deletePayment(YapePayment x) async {
    await AppDb.instance.deletePayment(x.id!);
    _deleteFile(x.imagePath);
    await load();
  }

  // ---- Negocios ----
  Future<void> saveBusiness(Business b) async {
    if (b.id == null) {
      await AppDb.instance.insertBusiness(b);
    } else {
      await AppDb.instance.updateBusiness(b);
    }
    await load();
  }

  Future<void> deleteBusiness(Business b) async {
    await AppDb.instance.deleteBusiness(b.id!);
    await load();
  }

  void _deleteFile(String? path) {
    if (path == null) return;
    try {
      File(path).deleteSync();
    } catch (_) {}
  }

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }
}

/// Da acceso al estado desde cualquier pantalla (sin paquetes extra).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// Se suscribe: úsalo dentro de build().
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Sin suscribirse: úsalo dentro de callbacks.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
