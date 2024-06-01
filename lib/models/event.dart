import '../services/database_helper.dart';

class Event {
  final String id;
  final String clientPhone;
  final String workerPhone;
  final DateTime date;
  String? location;

  Event({
    required this.id,
    required this.clientPhone,
    required this.workerPhone,
    required this.date,
    this.location,
  });

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'client_phone': clientPhone,
      'worker_phone': workerPhone,
      'date': date.toIso8601String(),
      'location': location,
    };
  }

  static Event fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['_id'],
      clientPhone: map['clientPhone'],
      workerPhone: map['worker_id'],
      date: DateTime.parse(map['date']),
      location: map['location'],
    );
  }

  Future<bool> saveToDatabase() async {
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
