enum AppointmentStatus {
  scheduled,
  confirmed,
  inProgress,
  completed,
  cancelled,
  noShow;

  static AppointmentStatus fromString(String? value) {
    return AppointmentStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppointmentStatus.scheduled,
    );
  }

  bool get isActive =>
      this != AppointmentStatus.cancelled && this != AppointmentStatus.noShow;

  AppointmentStatus? get nextStatus {
    return switch (this) {
      AppointmentStatus.scheduled => AppointmentStatus.confirmed,
      AppointmentStatus.confirmed => AppointmentStatus.inProgress,
      AppointmentStatus.inProgress => AppointmentStatus.completed,
      _ => null,
    };
  }
}

class Appointment {
  const Appointment({
    required this.id,
    required this.clientId,
    required this.workerId,
    required this.startTime,
    required this.durationMinutes,
    this.title = '',
    this.notes = '',
    this.serviceIds = const [],
    this.totalPrice = 0.0,
    this.status = AppointmentStatus.scheduled,
  });

  final String id;
  final String clientId;
  final String workerId;
  final DateTime startTime;
  final int durationMinutes;
  final String title;
  final String notes;
  final List<String> serviceIds;
  final double totalPrice;
  final AppointmentStatus status;

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));

  bool overlapsWith(Appointment other) {
    if (!status.isActive || !other.status.isActive) return false;
    return startTime.isBefore(other.endTime) &&
        endTime.isAfter(other.startTime);
  }

  Appointment copyWith({
    String? id,
    String? clientId,
    String? workerId,
    DateTime? startTime,
    int? durationMinutes,
    String? title,
    String? notes,
    List<String>? serviceIds,
    double? totalPrice,
    AppointmentStatus? status,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      workerId: workerId ?? this.workerId,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      serviceIds: serviceIds ?? this.serviceIds,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'worker_id': workerId,
      'start_time': startTime.toIso8601String(),
      'duration_minutes': durationMinutes,
      'title': title,
      'notes': notes,
      'service_ids': serviceIds.join(','),
      'total_price': totalPrice,
      'status': status.name,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    final rawServices = (map['service_ids'] as String?) ?? '';
    final parsedServices = rawServices.isEmpty
        ? <String>[]
        : rawServices.split(',').where((e) => e.isNotEmpty).toList();

    return Appointment(
      id: map['id'] as String,
      clientId: map['client_id'] as String,
      workerId: map['worker_id'] as String,
      startTime: DateTime.parse(map['start_time'] as String),
      durationMinutes: (map['duration_minutes'] as int?) ?? 30,
      title: (map['title'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      serviceIds: parsedServices,
      totalPrice: (map['total_price'] as num?)?.toDouble() ?? 0.0,
      status: AppointmentStatus.fromString(map['status'] as String?),
    );
  }
}
