import 'dart:ui';

import '../services/database_helper.dart';
import 'event.dart';

class Worker {
  final String id;
  final String name;
  final String phone;
  final Color? color;
  final Future<List<Event>> eventsFuture;

  Worker({required this.id, required this.name, required this.phone, required this.color})
      : eventsFuture = retrieveEvents(phone);

  Map<String, dynamic> toMap() {
    return {'_id': id, 'name': name, 'phone': phone, 'color': color};
  }

  static Worker fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['_id'],
      name: map['name'],
      phone: map['phone'],
      color: Color(map['color']),
    );
  }

  static Future<List<Event>> retrieveEvents(String name) async {
    final List<Map<String, dynamic>> maps =
        await DatabaseHelper.instance.queryAll('events');
    final List<Event> events = [];
    for (int i = 0; i < maps.length; i++) {
      if (maps[i]['worker_id'] == name) {
        events.add(Event.fromMap(maps[i]));
      }
    }
    return events;
  }

  Future<bool> saveToDatabase() async {
    DatabaseHelper.instance.insert('workers', toMap());
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    DatabaseHelper.instance.delete('workers', id);
    return true;
  }

  Future<bool> updateInDatabase() async {
    DatabaseHelper.instance.update('workers', toMap());
    return true;
  }
}
