class Dayplan {
  final int id;
  final DateTime? date;
  final String? dayType;
  final int? weekAgendaId;

  Dayplan({
    required this.id,
    this.date,
    this.dayType,
    this.weekAgendaId,
  });

  factory Dayplan.fromJson(Map<String, dynamic> json) {
    return Dayplan(
      id: json['id'],
      date: json['date'] != null 
          ? DateTime.parse(json['date']) 
          : null,
      dayType: json['dayType'],
      weekAgendaId: json['weekAgendaId'],
    );
  }
}