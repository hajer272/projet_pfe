class AgendaSemaine {
  final int id;
  final DateTime? dateDebutSemaine;
  final String? statut;
  final int? docteurId;

  AgendaSemaine({
    required this.id,
    this.dateDebutSemaine,
    this.statut,
    this.docteurId,
  });

  factory AgendaSemaine.fromJson(Map<String, dynamic> json) {
    return AgendaSemaine(
      id: json['id'],
      dateDebutSemaine: json['date_debut_semaine'] != null 
          ? DateTime.parse(json['date_debut_semaine']) 
          : (json['weekStartDate'] != null ? DateTime.parse(json['weekStartDate']) : null),
      statut: json['statut'] ?? json['status'],
      docteurId: json['docteur_id'] ?? json['doctorId'],
    );
  }
}