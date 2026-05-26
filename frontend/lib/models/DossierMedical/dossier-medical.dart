class DossierMedical {
  final int id;
  final String? historique;
  final String? allergies;
  final String? ordonnance;
  final String? analyses;
  final String? radios;
  final String? medicaments;
  final int? patientId;

  DossierMedical({
    required this.id,
    this.historique,
    this.allergies,
    this.ordonnance,
    this.analyses,
    this.radios,
    this.medicaments,
    this.patientId,
  });

  factory DossierMedical.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    return DossierMedical(
      id: json['id'] ?? 0,
      historique: attrs['historique'],
      allergies: attrs['allergies'],
      ordonnance: attrs['ordonnance'],
      analyses: attrs['analyses'],
      radios: attrs['radios'],
      medicaments: attrs['medicaments'],
      patientId: attrs['patient']?['data']?['id'],
    );
  }

  Map<String, dynamic> toJson() => {
        'historique': historique,
        'allergies': allergies,
        'ordonnance': ordonnance,
        'analyses': analyses,
        'radios': radios,
        'medicaments': medicaments,
        'patient': patientId,
      };
}
