import '../services/database_helper.dart';

class Event {
  final String id;
  final String clientPhone;
  final String workerPhone;
  final DateTime date;
  final Duration duration;
  String? description;

  Event({
    required this.id,
    required this.clientPhone,
    required this.workerPhone,
    required this.date,
    required this.duration,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'client_phone': clientPhone,
      'worker_phone': workerPhone,
      'date': date.toIso8601String(),
      'description': description,
      'duration': duration.inMinutes,
    };
  }

  static Event fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['_id'],
      clientPhone: map['clientPhone'],
      workerPhone: map['worker_id'],
      date: DateTime.parse(map['date']),
      duration: Duration(minutes: map['duration']),
      description: map['description'],
    );
  }

  Future<bool> saveToDatabase() async {
    final List<Map<String, dynamic>> maps =
        await DatabaseHelper.instance.queryAll('events');
    for (int i = 0; i < maps.length; i++) {
      if (maps[i]['worker_phone'] == workerPhone &&
          DateTime.parse(maps[i]['date']).isAtSameMomentAs(date)) {
        return false;
      }
    }
    DatabaseHelper.instance.insert('events', toMap());
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    DatabaseHelper.instance.delete('events', id);
    return true;
  }

  Future<bool> updateInDatabase() async {
    DatabaseHelper.instance.update('events', toMap());
    return true;
  }
}
