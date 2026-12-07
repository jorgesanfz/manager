import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/appointment.dart';
import '../models/client.dart';
import '../models/product.dart';
import '../models/salon_service.dart';
import '../models/worker.dart';
import '../seed/demo_salon_data.dart';
import 'salon_repository.dart';

class SqliteSalonRepository implements SalonRepository {
  SqliteSalonRepository({this.dbName = 'salon_manager.db'});

  final String dbName;
  Database? _db;

  static const _version = 1;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = p.join(dir.path, dbName);

    _db = await openDatabase(
      path,
      version: _version,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE workers (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL DEFAULT '',
            role TEXT NOT NULL DEFAULT '',
            color_value INTEGER NOT NULL,
            active INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE clients (
            id TEXT PRIMARY KEY,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL DEFAULT '',
            phone TEXT NOT NULL DEFAULT '',
            email TEXT NOT NULL DEFAULT '',
            hair_notes TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE services (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            duration_minutes INTEGER NOT NULL,
            price REAL NOT NULL,
            active INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE products (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            brand TEXT NOT NULL DEFAULT '',
            category TEXT NOT NULL,
            price REAL NOT NULL,
            stock INTEGER NOT NULL DEFAULT 0,
            low_stock_threshold INTEGER NOT NULL DEFAULT 3,
            description TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE appointments (
            id TEXT PRIMARY KEY,
            client_id TEXT NOT NULL,
            worker_id TEXT NOT NULL,
            start_time TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            title TEXT NOT NULL DEFAULT '',
            notes TEXT NOT NULL DEFAULT '',
            service_ids TEXT NOT NULL DEFAULT '',
            total_price REAL NOT NULL DEFAULT 0,
            status TEXT NOT NULL DEFAULT 'scheduled'
          )
        ''');

        await db.execute(
            'CREATE INDEX idx_appointments_start ON appointments (start_time)');
        await db.execute(
            'CREATE INDEX idx_appointments_worker ON appointments (worker_id)');
        await db.execute(
            'CREATE INDEX idx_appointments_client ON appointments (client_id)');
      },
    );

    // Seed starter data on very first launch when database is empty
    final existingWorkers =
        Sqflite.firstIntValue(await _db!.rawQuery('SELECT COUNT(*) FROM workers')) ??
            0;
    final existingServices =
        Sqflite.firstIntValue(await _db!.rawQuery('SELECT COUNT(*) FROM services')) ??
            0;
    if (existingWorkers == 0 && existingServices == 0) {
      await seedDemoData();
    }
  }

  @override
  Future<List<Worker>> getWorkers() async {
    final db = await _database;
    final rows = await db.query('workers', orderBy: 'name ASC');
    return rows.map(Worker.fromMap).toList();
  }

  @override
  Future<void> upsertWorker(Worker worker) async {
    final db = await _database;
    await db.insert(
      'workers',
      worker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteWorker(String id) async {
    final db = await _database;
    await db.delete('workers', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Client>> getClients() async {
    final db = await _database;
    final rows = await db.query('clients', orderBy: 'first_name ASC, last_name ASC');
    return rows.map(Client.fromMap).toList();
  }

  @override
  Future<void> upsertClient(Client client) async {
    final db = await _database;
    await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteClient(String id) async {
    final db = await _database;
    await db.delete('clients', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<SalonService>> getServices() async {
    final db = await _database;
    final rows = await db.query('services', orderBy: 'name ASC');
    return rows.map(SalonService.fromMap).toList();
  }

  @override
  Future<void> upsertService(SalonService service) async {
    final db = await _database;
    await db.insert(
      'services',
      service.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteService(String id) async {
    final db = await _database;
    await db.delete('services', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Product>> getProducts() async {
    final db = await _database;
    final rows = await db.query('products', orderBy: 'name ASC');
    return rows.map(Product.fromMap).toList();
  }

  @override
  Future<void> upsertProduct(Product product) async {
    final db = await _database;
    await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProduct(String id) async {
    final db = await _database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Appointment>> getAppointments() async {
    final db = await _database;
    final rows = await db.query('appointments', orderBy: 'start_time ASC');
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> upsertAppointment(Appointment appointment) async {
    final db = await _database;
    await db.insert(
      'appointments',
      appointment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteAppointment(String id) async {
    final db = await _database;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> clearAll() async {
    final db = await _database;
    final batch = db.batch();
    batch.delete('appointments');
    batch.delete('products');
    batch.delete('services');
    batch.delete('clients');
    batch.delete('workers');
    await batch.commit(noResult: true);
  }

  @override
  Future<void> seedDemoData({DateTime? referenceDate}) async {
    final db = await _database;
    final bundle = DemoSalonData.create(referenceDate: referenceDate);
    await clearAll();
    final batch = db.batch();
    for (final w in bundle.workers) {
      batch.insert('workers', w.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final c in bundle.clients) {
      batch.insert('clients', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final s in bundle.services) {
      batch.insert('services', s.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final prod in bundle.products) {
      batch.insert('products', prod.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final a in bundle.appointments) {
      batch.insert('appointments', a.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
