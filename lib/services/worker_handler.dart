import 'package:sqflite/sqflite.dart';

import 'package:manager/services/database_helper.dart';
import 'package:manager/models/worker.dart';

class WorkerHandler {
  WorkerHandler._privateConstructor();
  static final WorkerHandler instance = WorkerHandler._privateConstructor();

  Future<List<Worker>> retrieveWorkers() async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('workers');

    return List.generate(maps.length, (i) {
      return Worker(
        id: maps[i]['_id'],
        name: maps[i]['name'],
        phone: maps[i]['phone'],
      );
    });
  }

  Future<void> insertWorker(Worker worker) async {
    Database db = await DatabaseHelper.instance.database;
    await db.insert(
      'workers',
      worker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}