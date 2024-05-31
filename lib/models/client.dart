import '../services/database_helper.dart';

class Client {
  final String id;
  final String name;
  final String lastName;
  final String phone;

  Client({
    required this.id,
    required this.name,
    required this.lastName,
    required this.phone,
  });

  // Convert a Client into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'last_name': lastName,
    };
  }

  // Convert a Map into a Client. The keys must correspond to the names of the
  // columns in the database.
  static Client fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['_id'],
      name: map['name'],
      phone: map['phone'],
      lastName: map['last_name'],
    );
  }

  Future<bool> saveToDatabase() async {
    // Save the client to the database

    // Check if the client already exists in the database
    final List<Map<String, dynamic>> maps =
        await DatabaseHelper.instance.queryAll('clients');
    for (int i = 0; i < maps.length; i++) {
      if (maps[i]['phone'] == phone) {
        return false;
      }
    }

    // Convert the Client to a Map and pass it to the insert method
    DatabaseHelper.instance.insert('clients', toMap());
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    // Delete the client from the database
    DatabaseHelper.instance.delete('clients', id);
    return true;
  }

  Future<bool> updateInDatabase() async {
    // Update the client in the database
    // Convert the Client to a Map and pass it to the update method
    DatabaseHelper.instance.update('clients', toMap());
    return true;
  }
}
