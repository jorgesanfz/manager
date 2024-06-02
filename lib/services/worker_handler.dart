import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'package:manager/services/database_helper.dart';
import 'package:manager/models/worker.dart';

class WorkerHandler extends ChangeNotifier {
  WorkerHandler._privateConstructor();

  static final WorkerHandler instance = WorkerHandler._privateConstructor();

  late List<Worker> workers;
  bool workersLoaded = false;

  Future<void> initWorkers() async {
    workers = await retrieveWorkers();
    workersLoaded = true;
    notifyListeners();
  }

  Future<List<Worker>> retrieveWorkers() async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('workers');

    return List.generate(maps.length, (i) {
      return Worker(
        id: maps[i]['_id'],
        name: maps[i]['name'],
        phone: maps[i]['phone'],
        color: Color(maps[i]['color']),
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

final workerHandlerProvider =
    ChangeNotifierProvider((ref) => WorkerHandler.instance);
