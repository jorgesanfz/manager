import '../services/database_helper.dart';

class Event {
  final String id;
  final String clientPhone;
  final String workerPhone;
  final DateTime date;
  final Duration duration;
  String? title;
  String? description;
  DateTime? startTime;
  DateTime? endTime;
  DateTime? endDate;
  int? color;

  Event({
    required this.id,
    required this.clientPhone,
    required this.workerPhone,
    required this.date,
    required this.duration,
    this.title,
    this.description,
    this.startTime,
    this.endTime,
    this.endDate,
    this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'client_phone': clientPhone,
      'worker_phone': workerPhone,
      'date': date.toIso8601String(),
      'duration': duration.inMinutes,
      'title': title ?? clientPhone,
      'description': description,
      'color': color,
      'start_time': startTime?.toIso8601String() ?? date.toIso8601String(),
      'end_time':
          endTime?.toIso8601String() ?? date.add(duration).toIso8601String(),
      'end_date': endDate?.toIso8601String() ?? date.toIso8601String(),
    };
  }

  static Event fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['_id'],
      clientPhone: map['client_phone'],
      workerPhone: map['worker_phone'],
      date: DateTime.parse(map['date']),
      duration: Duration(minutes: map['duration']),
      title: map['title'],
      description: map['description'],
      startTime: map['start_time'] != null
          ? DateTime.parse(map['start_time'])
          : DateTime.parse(map['date']),
      endTime: map['endTime'] != null
          ? DateTime.parse(map['end_time'])
          : DateTime.parse(map['date']).add(Duration(minutes: map['duration'])),
      endDate: map['endDate'] != null
          ? DateTime.parse(map['end_date'])
          : DateTime.parse(map['date']),
      color: map['color'],
    );
  }

  Future<bool> saveToDatabase() async {
    final List<Map<String, dynamic>> maps =
    await DatabaseHelper.instance.queryAll('events');
    if (maps.any((map) =>
    map['worker_phone'] == workerPhone &&
        DateTime.parse(map['date']).isAtSameMomentAs(date))) {
      return false;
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
