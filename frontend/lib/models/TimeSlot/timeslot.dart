class TimeSlot {
  final int id;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool? isActive;
  final int? dayplanId;
  final int? appointmentId;

  TimeSlot({
    required this.id,
    this.startTime,
    this.endTime,
    this.isActive,
    this.dayplanId,
    this.appointmentId,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'],
      startTime: json['startTime'] != null 
          ? DateTime.parse(json['startTime']) 
          : null,
      endTime: json['endTime'] != null 
          ? DateTime.parse(json['endTime']) 
          : null,
      isActive: json['isActive'],
      dayplanId: json['dayplanId'],
      appointmentId: json['appointmentId'],
    );
  }
}