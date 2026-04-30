class WeekAgenda {
  final int id;
  final DateTime? weekStartDate;
  final String? status;
  final int? doctorId;

  WeekAgenda({
    required this.id,
    this.weekStartDate,
    this.status,
    this.doctorId,
  });

  factory WeekAgenda.fromJson(Map<String, dynamic> json) {
    return WeekAgenda(
      id: json['id'],
      weekStartDate: json['weekStartDate'] != null 
          ? DateTime.parse(json['weekStartDate']) 
          : null,
      status: json['status'],
      doctorId: json['doctorId'],
    );
  }
}