import '../services/database_helper.dart';

class Event {
  final String id;
  final String clientPhone;
  final String workerPhone;
  final DateTime date;
  final Duration duration;
  String? description;
  DateTime? startTime;
  DateTime? endTime;
  DateTime? endDate;
  String? title;

  Event({
    required this.id,
    required this.clientPhone,
    required this.workerPhone,
    required this.date,
    required this.duration,
    this.description,
    this.startTime,
    this.endTime,
    this.endDate,
    this.title,
  });

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'clientPhone': clientPhone,
      'workerPhone': workerPhone,
      'date': date.toIso8601String(),
      'duration': duration.inMinutes,
      'title': title ?? clientPhone,
      'description': description,
      'startTime': startTime?.toIso8601String() ?? date.toIso8601String(),
      'endTime':
          endTime?.toIso8601String() ?? date.add(duration).toIso8601String(),
      'endDate': endDate?.toIso8601String() ?? date.toIso8601String(),
    };
  }

  static Event fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['_id'],
      clientPhone: map['clientPhone'],
      workerPhone: map['workerPhone'],
      date: DateTime.parse(map['date']),
      duration: Duration(minutes: map['duration']),
      title: map['title'],
      description: map['description'],
      startTime: map['startTime'] != null
          ? DateTime.parse(map['startTime'])
          : DateTime.parse(map['date']),
      endTime: map['endTime'] != null
          ? DateTime.parse(map['endTime'])
          : DateTime.parse(map['date']).add(Duration(minutes: map['duration'])),
      endDate: map['endDate'] != null
          ? DateTime.parse(map['endDate'])
          : DateTime.parse(map['date']),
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
