import 'package:flutter/material.dart';

class Worker {
  const Worker({
    required this.id,
    required this.name,
    required this.phone,
    required this.colorValue,
    this.role = '',
    this.active = true,
  });

  final String id;
  final String name;
  final String phone;
  final String role;
  final int colorValue;
  final bool active;

  Color get color => Color(colorValue);

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Worker copyWith({
    String? id,
    String? name,
    String? phone,
    String? role,
    int? colorValue,
    bool? active,
  }) {
    return Worker(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      colorValue: colorValue ?? this.colorValue,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role,
      'color_value': colorValue,
      'active': active ? 1 : 0,
    };
  }

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: (map['phone'] as String?) ?? '',
      role: (map['role'] as String?) ?? '',
      colorValue: (map['color_value'] as int?) ?? 0xFF3D5A4C,
      active: (map['active'] as int? ?? 1) == 1,
    );
  }
}
