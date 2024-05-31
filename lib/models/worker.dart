import '../services/database_helper.dart';

class Worker {
  final String id;
  final String name;

  Worker({required this.id, required this.name});

  // Convert a Worker into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {'_id': id, 'name': name};
  }

  // Convert a Map into a Worker. The keys must correspond to the names of the
  // columns in the database.
  static Worker fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['_id'],
      name: map['name'],
    );
  }

  Future<bool> saveToDatabase() async {
    // Save the worker to the database
    // Convert the Worker to a Map and pass it to the insert method
    DatabaseHelper.instance.insert('workers', toMap());
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    // Delete the worker from the database
    DatabaseHelper.instance.delete('workers', id);
    return true;
  }

  Future<bool> updateInDatabase() async {
    // Update the worker in the database
    // Convert the Worker to a Map and pass it to the update method
    DatabaseHelper.instance.update('workers', toMap());
    return true;
  }
}
