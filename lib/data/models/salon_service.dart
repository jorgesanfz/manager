enum ServiceCategory {
  cut,
  color,
  styling,
  treatment,
  beard,
  other;

  static ServiceCategory fromString(String? value) {
    return ServiceCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ServiceCategory.other,
    );
  }
}

class SalonService {
  const SalonService({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.price,
    this.description = '',
    this.active = true,
  });

  final String id;
  final String name;
  final ServiceCategory category;
  final String description;
  final int durationMinutes;
  final double price;
  final bool active;

  SalonService copyWith({
    String? id,
    String? name,
    ServiceCategory? category,
    String? description,
    int? durationMinutes,
    double? price,
    bool? active,
  }) {
    return SalonService(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'description': description,
      'duration_minutes': durationMinutes,
      'price': price,
      'active': active ? 1 : 0,
    };
  }

  factory SalonService.fromMap(Map<String, dynamic> map) {
    return SalonService(
      id: map['id'] as String,
      name: map['name'] as String,
      category: ServiceCategory.fromString(map['category'] as String?),
      description: (map['description'] as String?) ?? '',
      durationMinutes: (map['duration_minutes'] as int?) ?? 30,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      active: (map['active'] as int? ?? 1) == 1,
    );
  }
}
