import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';
import '../models/event.dart';

class EventsHandler extends ChangeNotifier {
  EventsHandler._privateConstructor();

  static final EventsHandler instance = EventsHandler._privateConstructor();

  late List<Event> events;
  bool eventsLoaded = false;

  Future<void> initEvents() async {
    events = await retrieveEvents();
    eventsLoaded = true;
    notifyListeners();
  }

  Future<bool> insertEvent(Event event) async {
    for (var e in events) {
      if (e.date == event.date && e.workerPhone == event.workerPhone) {
        return false;
      }
    }
    await DatabaseHelper.instance.insert('events', event.toMap());
    events.add(event);
    notifyListeners();
    return true;
  }

  Future<List<Event>> retrieveEvents() async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('events');

    return List.generate(maps.length, (i) {
      return Event(
        id: maps[i]['_id'],
        clientPhone: maps[i]['client_phone'],
        workerPhone: maps[i]['worker_phone'],
        date: DateTime.parse(maps[i]['date']),
        duration: Duration(minutes: maps[i]['duration'] ?? 0),
        title: maps[i]['title'],
        description: maps[i]['description'],
        color: maps[i]['color'],
        startTime: maps[i]['start_time'] != null
            ? DateTime.parse(maps[i]['start_time'])
            : DateTime.parse(maps[i]['date']),
        endTime: maps[i]['end_time'] != null
            ? DateTime.parse(maps[i]['end_time'])
            : DateTime.parse(maps[i]['date']).add(
                Duration(minutes: maps[i]['duration'] ?? 0),
              ),
        endDate: maps[i]['end_date'] != null
            ? DateTime.parse(maps[i]['end_date'])
            : DateTime.parse(maps[i]['date']),
      );
    });
  }

  Future<List<Event>> retrieveByWorker(String workerPhone) async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db
        .query('events', where: 'worker_phone = ?', whereArgs: [workerPhone]);

    return List.generate(maps.length, (i) {
      return Event(
        id: maps[i]['_id'],
        clientPhone: maps[i]['client_phone'],
        workerPhone: maps[i]['worker_phone'],
        date: DateTime.parse(maps[i]['date']),
        duration: Duration(minutes: maps[i]['duration'] ?? 0),
        title: maps[i]['title'],
        description: maps[i]['description'],
        color: maps[i]['color'],
        startTime: maps[i]['start_time'] != null
            ? DateTime.parse(maps[i]['start_time'])
            : DateTime.parse(maps[i]['date']),
        endTime: maps[i]['end_time'] != null
            ? DateTime.parse(maps[i]['end_time'])
            : DateTime.parse(maps[i]['date']).add(
                Duration(minutes: maps[i]['duration'] ?? 0),
              ),
        endDate: maps[i]['end_date'] != null
            ? DateTime.parse(maps[i]['end_date'])
            : DateTime.parse(maps[i]['date']),
      );
    });
  }

  Future<List<Event>> retrieveByDate(String date) async {
    Database db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps =
        await db.query('events', where: 'date = ?', whereArgs: [date]);

    return List.generate(maps.length, (i) {
      print(maps[i]['color']);
      print(maps[i]['title']);
      return Event(
        id: maps[i]['_id'],
        clientPhone: maps[i]['client_phone'],
        workerPhone: maps[i]['worker_phone'],
        date: maps[i]['date'],
        duration: maps[i]['duration'],
        title: maps[i]['title'],
        description: maps[i]['description'],
        color: maps[i]['color'],
        startTime: maps[i]['start_time'],
        endTime: maps[i]['end_time'],
        endDate: maps[i]['end_date'],
      );
    });
  }
}

final eventsHandlerProvider =
    ChangeNotifierProvider((ref) => EventsHandler.instance);
