import '../services/database_helper.dart';

class Event {
  final String id;
  final String clientPhone;
  final String workerId;
  final DateTime date;
  String? location;

  Event({
    required this.id,
    required this.clientPhone,
    required this.workerId,
    required this.date,
    this.location,
  });

  // Convert a Event into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'client': clientPhone,
      'worker_id': workerId,
      'date': date.toIso8601String(),
      'location': location,
    };
  }

  // Convert a Map into a Event. The keys must correspond to the names of the
  // columns in the database.
  static Event fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['_id'],
      clientPhone: map['clientPhone'],
      workerId: map['worker_id'],
      date: DateTime.parse(map['date']),
      location: map['location'],
    );
  }

  Future<bool> saveToDatabase() async {
    // Save the event to the database
    // Convert the Event to a Map and pass it to the insert method
    DatabaseHelper.instance.insert('events', toMap());
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    // Delete the event from the database
    DatabaseHelper.instance.delete('events', id);
    return true;
  }

  Future<bool> updateInDatabase() async {
    // Update the event in the database
    // Convert the Event to a Map and pass it to the update method
    DatabaseHelper.instance.update('events', toMap());
    return true;
  }
}
