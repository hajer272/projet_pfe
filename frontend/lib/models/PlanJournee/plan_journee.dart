class PlanJournee {
  final int id;
  final DateTime? date;
  final String? jourSemaine;
  final String? typeJournee;
  final int? agendaSemaineId;

  PlanJournee({
    required this.id,
    this.date,
    this.jourSemaine,
    this.typeJournee,
    this.agendaSemaineId,
  });

  factory PlanJournee.fromJson(Map<String, dynamic> json) {
    return PlanJournee(
      id: json['id'],
      date: json['date'] != null 
          ? DateTime.parse(json['date']) 
          : null,
      jourSemaine: json['jour_semaine'] ?? json['dayOfWeek'],
      typeJournee: json['type_journee'] ?? json['dayType'],
      agendaSemaineId: json['agenda_semaine_id'] ?? json['weekAgendaId'],
    );
  }
}