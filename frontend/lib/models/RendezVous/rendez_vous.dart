class RendezVous {
  final int id;
  final int? patientId;
  final int? docteurId;
  final DateTime? dateRendezVous;
  final String? statut;

  RendezVous({
    required this.id,
    this.patientId,
    this.docteurId,
    this.dateRendezVous,
    this.statut,
  });

  factory RendezVous.fromJson(Map<String, dynamic> json) {
    return RendezVous(
      id: json['id'],
      patientId: json['patient_id'],
      docteurId: json['docteur_id'],
      dateRendezVous: json['date_rendez_vous'] != null 
          ? DateTime.parse(json['date_rendez_vous']) 
          : null,
      statut: json['statut_rendez_vous'],
    );
  }
}