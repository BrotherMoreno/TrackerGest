import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/business.dart';
import '../models/yape_payment.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();
  Database? _db;

  // ---- Modo demo en memoria (solo web / Chrome) ----
  final List<YapePayment> _wp = [];
  final List<Business> _wb = [];
  int _wid = 100;
  bool _seeded = false;

  void _seed() {
    if (_seeded) return;
    _seeded = true;
    _wb.addAll(const [
      Business(id: 1, name: 'Bodega Central', colorIndex: 1),
      Business(id: 2, name: 'Puesto del Mercado', colorIndex: 2),
    ]);
    DateTime d(int back, int h) {
      final n = DateTime.now().subtract(Duration(days: back));
      return DateTime(n.year, n.month, n.day, h, 15);
    }

    _wp.addAll([
      YapePayment(id: 1, businessId: 1, name: 'JUAN PEREZ M.', amount: 25.5, dateTime: d(0, 15), operation: '10293847'),
      YapePayment(id: 2, businessId: 1, name: 'Maria Lopez R.', amount: 120, dateTime: d(0, 11), operation: '10293001'),
      YapePayment(id: 3, businessId: 2, name: 'Carlos Ruiz T.', amount: 45, dateTime: d(1, 18), operation: '10292500'),
      YapePayment(id: 4, businessId: 2, name: 'Ana Torres', amount: 18, dateTime: d(2, 9), operation: '10291100'),
      YapePayment(id: 5, businessId: 1, name: 'Proveedor Gloria', amount: 60, dateTime: d(3, 10), operation: '10290900', direction: Direction.sent),
      YapePayment(id: 6, businessId: 2, name: 'Luis Vega', amount: 32.5, dateTime: d(5, 16), operation: '10290100'),
    ]);
  }

  // ---- SQLite (Android) ----
  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'yape_tracker.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (d, _) async {
        await _createBusinesses(d);
        await d.execute('''
          CREATE TABLE payments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            business_id INTEGER,
            name TEXT NOT NULL,
            amount REAL NOT NULL,
            date_time TEXT NOT NULL,
            operation TEXT UNIQUE,
            direction TEXT NOT NULL,
            image_path TEXT,
            raw_text TEXT
          )''');
        await d.insert('businesses', {'name': 'Mi negocio', 'color_index': 0});
      },
      onUpgrade: (d, oldV, _) async {
        if (oldV < 2) {
          await _createBusinesses(d);
          await d.execute('ALTER TABLE payments ADD COLUMN business_id INTEGER');
          final id = await d.insert('businesses', {'name': 'Mi negocio', 'color_index': 0});
          await d.update('payments', {'business_id': id});
        }
      },
    );
  }

  static Future<void> _createBusinesses(Database d) => d.execute('''
        CREATE TABLE businesses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          color_index INTEGER NOT NULL DEFAULT 0
        )''');

  // ---- Pagos ----
  /// Devuelve false si ya existía (misma operación).
  Future<bool> insertPayment(YapePayment x) async {
    if (kIsWeb) {
      _seed();
      if (x.operation != null && _wp.any((e) => e.operation == x.operation)) return false;
      _wp.add(YapePayment(
        id: _wid++,
        businessId: x.businessId,
        name: x.name,
        amount: x.amount,
        dateTime: x.dateTime,
        operation: x.operation,
        direction: x.direction,
        imagePath: x.imagePath,
        rawText: x.rawText,
      ));
      return true;
    }
    final d = await db;
    final id = await d.insert('payments', x.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.ignore);
    return id != 0;
  }

  Future<void> updatePayment(YapePayment x) async {
    if (kIsWeb) {
      final i = _wp.indexWhere((e) => e.id == x.id);
      if (i != -1) _wp[i] = x;
      return;
    }
    final d = await db;
    await d.update('payments', x.toMap(), where: 'id = ?', whereArgs: [x.id]);
  }

  Future<void> deletePayment(int id) async {
    if (kIsWeb) {
      _wp.removeWhere((e) => e.id == id);
      return;
    }
    final d = await db;
    await d.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<YapePayment>> allPayments() async {
    if (kIsWeb) {
      _seed();
      return [..._wp]..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    }
    final d = await db;
    final rows = await d.query('payments', orderBy: 'date_time DESC');
    return rows.map(YapePayment.fromMap).toList();
  }

  // ---- Negocios ----
  Future<List<Business>> allBusinesses() async {
    if (kIsWeb) {
      _seed();
      return [..._wb];
    }
    final d = await db;
    final rows = await d.query('businesses', orderBy: 'id ASC');
    return rows.map(Business.fromMap).toList();
  }

  Future<int> insertBusiness(Business b) async {
    if (kIsWeb) {
      final id = _wid++;
      _wb.add(Business(id: id, name: b.name, colorIndex: b.colorIndex));
      return id;
    }
    final d = await db;
    return d.insert('businesses', b.toMap()..remove('id'));
  }

  Future<void> updateBusiness(Business b) async {
    if (kIsWeb) {
      final i = _wb.indexWhere((e) => e.id == b.id);
      if (i != -1) _wb[i] = b;
      return;
    }
    final d = await db;
    await d.update('businesses', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
  }

  /// Borra el negocio; sus pagos NO se borran: quedan "Sin negocio".
  Future<void> deleteBusiness(int id) async {
    if (kIsWeb) {
      for (var i = 0; i < _wp.length; i++) {
        if (_wp[i].businessId == id) _wp[i] = _wp[i].copyWith(clearBusiness: true);
      }
      _wb.removeWhere((e) => e.id == id);
      return;
    }
    final d = await db;
    await d.transaction((t) async {
      await t.update('payments', {'business_id': null}, where: 'business_id = ?', whereArgs: [id]);
      await t.delete('businesses', where: 'id = ?', whereArgs: [id]);
    });
  }
}
