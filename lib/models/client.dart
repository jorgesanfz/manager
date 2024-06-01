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

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'last_name': lastName,
    };
  }

  static Client fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['_id'],
      name: map['name'],
      phone: map['phone'],
      lastName: map['last_name'],
    );
  }

  Future<bool> saveToDatabase() async {
    final List<Map<String, dynamic>> maps =
        await DatabaseHelper.instance.queryAll('clients');
    for (int i = 0; i < maps.length; i++) {
      if (maps[i]['phone'] == phone) {
        return false;
      }
    }

    DatabaseHelper.instance.insert('clients', toMap());
    return true;
  }

  Future<bool> deleteFromDatabase() async {
    DatabaseHelper.instance.delete('clients', id);
    return true;
  }

  Future<bool> updateInDatabase() async {
    DatabaseHelper.instance.update('clients', toMap());
    return true;
  }
}
