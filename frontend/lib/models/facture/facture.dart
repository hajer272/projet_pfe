class Facture {
  final int id;
  final double montant;
  final String statut;
  final int? patientId;
  final DateTime createdAt;

  Facture({
    required this.id,
    required this.montant,
    required this.statut,
    this.patientId,
    required this.createdAt,
  });

  factory Facture.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    return Facture(
      id: json['id'] ?? 0,
      montant: (attrs['montant'] ?? 0).toDouble(),
      statut: attrs['statut'] ?? 'EN_ATTENTE',
      patientId: attrs['patient']?['data']?['id'],
      createdAt: DateTime.tryParse(attrs['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'montant': montant,
        'statut': statut,
        'patient': patientId,
      };
}
