import 'worker.dart';

class Event {
  final String name;
  String? location;
  final DateTime date;
  final Worker worker;

  Event(
      {required this.worker,
      required this.name,
      required this.date,
      this.location});

  Future<bool> saveToDatabase() async {
    // Save the event to the database
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    // Delete the event from the database
    return true;
  }

  Future<bool> updateInDatabase() async {
    // Update the event in the database
    return true;
  }
}
