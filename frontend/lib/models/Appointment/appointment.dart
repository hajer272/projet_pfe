class Appointment {
  final int id;
  final int? patientId;
  final int? doctorId;
  final DateTime? appointmentDate;
  final String? status;

  Appointment({
    required this.id,
    this.patientId,
    this.doctorId,
    this.appointmentDate,
    this.status,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      patientId: json['patientId'],
      doctorId: json['doctorId'],
      appointmentDate: json['appointmentDate'] != null 
          ? DateTime.parse(json['appointmentDate']) 
          : null,
      status: json['status'],
    );
  }
}