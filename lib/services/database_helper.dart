import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;
  static const _databaseName = "manager.db";
  static const _databaseVersion = 1;

  static const tableWorkers = '''
        CREATE TABLE workers (
          phone TEXT PRIMARY KEY,
          _id TEXT NOT NULL UNIQUE,
          name TEXT NOT NULL,
          color INTEGER NOT NULL
        );
        ''';

  static const tableClients = '''
        CREATE TABLE clients (
          phone TEXT PRIMARY KEY,
          _id TEXT NOT NULL UNIQUE,
          name TEXT NOT NULL,
          last_name TEXT NOT NULL
        );
        ''';

  static const tableEvents = '''
        CREATE TABLE events (
          _id TEXT PRIMARY KEY,
          client_phone TEXT NOT NULL,
          worker_phone TEXT NOT NULL,
          date TEXT NOT NULL,
          duration INTEGER NOT NULL,
          title TEXT,
          description TEXT,
          color INTEGER,
          start_time TEXT,
          end_time TEXT,
          end_date TEXT,
          FOREIGN KEY(worker_phone) REFERENCES workers(phone)
          FOREIGN KEY(client_phone) REFERENCES clients(phone)
        );
        ''';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = "${documentsDirectory.path}/$_databaseName";
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute(tableWorkers);
    await db.execute(tableClients);
    await db.execute(tableEvents);
  }

  Future<int> insert(String table, Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert(table, row);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    Database db = await instance.database;
    return await db.query(table);
  }

  Future<int> update(String table, Map<String, dynamic> row) async {
    Database db = await instance.database;
    int id = row['_id'];
    return await db.update(table, row, where: '_id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, String id) async {
    Database db = await instance.database;
    return await db.delete(table, where: '_id = ?', whereArgs: [id]);
  }
}
