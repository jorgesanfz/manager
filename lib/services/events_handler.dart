import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';
import '../models/event.dart';

class EventsHandler {
  EventsHandler._privateConstructor();
  static final EventsHandler instance = EventsHandler._privateConstructor();

  Future<List<Event>> retrieveEvents() async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('events');

    return List.generate(maps.length, (i) {
      print(i);
      return Event(
        id: maps[i]['_id'],
        clientPhone: maps[i]['client_phone'],
        workerPhone: maps[i]['worker_phone'],
        date: DateTime.parse(maps[i]['date']),
        duration: Duration(minutes: maps[i]['duration'] ?? 0),
      );
    });
  }

  Future<List<Event>> retrieveByWorker(String workerPhone) async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('events', where: 'worker_phone = ?', whereArgs: [workerPhone]);

    return List.generate(maps.length, (i) {
      return Event(
        id: maps[i]['_id'],
        clientPhone: maps[i]['client_phone'],
        workerPhone: maps[i]['worker_phone'],
        date: DateTime.parse(maps[i]['date']),
        duration: Duration(minutes: maps[i]['duration'] ?? 0),
      );
    });
  }

  Future<List<Event>> retrieveByDate(String date) async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('events', where: 'date = ?', whereArgs: [date]);

    return List.generate(maps.length, (i) {
      return Event(
        id: maps[i]['_id'],
        clientPhone: maps[i]['client_phone'],
        workerPhone: maps[i]['worker_phone'],
        date: maps[i]['date'],
        duration: maps[i]['duration'],
      );
    });
  }
}