class Worker {
  final String id;
  final String name;

  Worker({required this.id, required this.name});

  // Convert a Worker into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {'_id': id, 'name': name};
  }
}