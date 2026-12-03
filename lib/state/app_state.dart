import 'dart:io';
import 'package:flutter/widgets.dart';
import '../models/business.dart';
import '../models/yape_payment.dart';
import '../services/db.dart';
import '../services/ocr_service.dart';

enum Period { today, month, all }

class AppState extends ChangeNotifier {
  final _ocr = OcrService();
  List<YapePayment> payments = [];
  List<Business> businesses = [];
  int? filterBusinessId; // null = todos
  bool busy = false;
  bool loaded = false;
  String? error; // si algo falla al iniciar, se muestra en pantalla

  Future<void> load() async {
    try {
      payments = await AppDb.instance.allPayments();
      businesses = await AppDb.instance.allBusinesses();
      if (filterBusinessId != null && businesses.every((b) => b.id != filterBusinessId)) {
        filterBusinessId = null;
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

  List<YapePayment> get visible =>
      filterBusinessId == null ? payments : paymentsOf(filterBusinessId);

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

  // ---- Pagos ----
  Future<String> importImages(List<String> paths, int businessId) async {
    busy = true;
    notifyListeners();
    var added = 0, dup = 0, failed = 0;
    for (final path in paths) {
      try {
        final pay = (await _ocr.process(path)).copyWith(businessId: businessId);
        if (await AppDb.instance.insertPayment(pay)) {
          added++;
        } else {
          dup++;
          _deleteFile(pay.imagePath);
        }
      } catch (_) {
        failed++;
      }
    }
    await load();
    busy = false;
    notifyListeners();
    final name = businessById(businessId)?.name ?? 'el negocio';
    return '$added agregadas a «$name»'
        '${dup > 0 ? ', $dup repetidas omitidas' : ''}'
        '${failed > 0 ? ', $failed no se pudieron leer' : ''}.';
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
