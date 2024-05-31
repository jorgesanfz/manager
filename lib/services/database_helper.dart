import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;
  static const _databaseName = "manager.db";
  static const _databaseVersion = 1;

  // make this a singleton class
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // open the database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // open the database and create it if it doesn't exist
  _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = "${documentsDirectory.path}/$_databaseName";
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate);
  }

  // SQL code to create the database table
Future _onCreate(Database db, int version) async {
  await db.execute('''
        CREATE TABLE workers (
          _id TEXT PRIMARY KEY,
          name TEXT NOT NULL
        );
        CREATE TABLE events (
          _id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          worker_id TEXT,
          date TEXT NOT NULL,
          location TEXT,
          FOREIGN KEY(worker_id) REFERENCES workers(_id)
        );
        CREATE TABLE clients (
          _id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          last_name TEXT NOT NULL,
          phone TEXT NOT NULL
        );
        ''');
}

// CRUD operations: Insert, Query, Update, Delete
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
