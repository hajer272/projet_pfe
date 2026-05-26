class CreneauHoraire {
  final int id;
  final String? heureDebut;
  final String? heureFin;
  final bool? estActif;
  final int? planJourneeId;
  final int? rendezVousId;

  CreneauHoraire({
    required this.id,
    this.heureDebut,
    this.heureFin,
    this.estActif,
    this.planJourneeId,
    this.rendezVousId,
  });

  factory CreneauHoraire.fromJson(Map<String, dynamic> json) {
    return CreneauHoraire(
      id: json['id'],
      heureDebut: json['heure_debut'] ?? json['startTime'],
      heureFin: json['heure_fin'] ?? json['endTime'],
      estActif: json['est_actif'] ?? json['isActive'],
      planJourneeId: json['plan_journee_id'] ?? json['dayplanId'],
      rendezVousId: json['rendez_vous_id'] ?? json['appointmentId'],
    );
  }
}