class Appointment {
  const Appointment({
    this.id,
    required this.clientName,
    required this.clientEmail,
    required this.clientPhone,
    required this.service,
    required this.appointmentDate,
    required this.appointmentTime,
    this.status = 'pending',
    this.createdAt,
    this.styleName,
    this.note,
  });

  final int? id;
  final String clientName;
  final String clientEmail;
  final String clientPhone;
  final String service;
  final String appointmentDate;
  final String appointmentTime;
  final String status;
  final DateTime? createdAt;
  final String? styleName;
  final String? note;

  Appointment copyWith({
    int? id,
    String? clientName,
    String? clientEmail,
    String? clientPhone,
    String? service,
    String? appointmentDate,
    String? appointmentTime,
    String? status,
    DateTime? createdAt,
    String? styleName,
    String? note,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      clientEmail: clientEmail ?? this.clientEmail,
      clientPhone: clientPhone ?? this.clientPhone,
      service: service ?? this.service,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      styleName: styleName ?? this.styleName,
      note: note ?? this.note,
    );
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final parsedId = rawId is int ? rawId : int.tryParse('${rawId ?? ''}');
    final rawCreatedAt = json['created_at'];
    final parsedCreatedAt = rawCreatedAt == null
        ? null
        : DateTime.tryParse(rawCreatedAt.toString());

    return Appointment(
      id: parsedId,
      clientName: (json['client_name'] ?? '').toString(),
      clientEmail: (json['client_email'] ?? '').toString(),
      clientPhone: (json['client_phone'] ?? '').toString(),
      service: (json['service'] ?? '').toString(),
      appointmentDate: (json['appointment_date'] ?? '').toString(),
      appointmentTime: (json['appointment_time'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'client_name': clientName.trim(),
      'client_email': clientEmail.trim(),
      'client_phone': clientPhone.trim(),
      'service': service.trim(),
      'appointment_date': appointmentDate,
      'appointment_time': appointmentTime,
      'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (styleName != null) 'style_name': styleName,
      if (note != null) 'note': note,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'client_name': clientName.trim(),
      'client_email': clientEmail.trim(),
      'client_phone': clientPhone.trim(),
      'service': service.trim(),
      'appointment_date': appointmentDate,
      'appointment_time': appointmentTime,
    };
  }
}
