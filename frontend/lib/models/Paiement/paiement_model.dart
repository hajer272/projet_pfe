class PaiementModel {
  final int? id;
  final double? montant;
  final String? devise;
  final String? statut;
  final String? stripeIdentifiantPaiement;
  final Map<String, dynamic>? rendezVous;

  PaiementModel({
    this.id,
    this.montant,
    this.devise,
    this.statut,
    this.stripeIdentifiantPaiement,
    this.rendezVous,
  });

  factory PaiementModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    return PaiementModel(
      id: json['id'],
      montant: attrs['montant'] != null 
          ? double.parse(attrs['montant'].toString()) 
          : (attrs['amount'] != null ? double.parse(attrs['amount'].toString()) : null),
      devise: attrs['devise'] ?? attrs['currency'],
      statut: attrs['statut'],
      stripeIdentifiantPaiement: attrs['stripe_identifiant_paiement'] ?? attrs['stripe_payment_intent_id'],
      rendezVous: (attrs['rendez_vous'] ?? attrs['appointment']) is Map ? (attrs['rendez_vous'] ?? attrs['appointment']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'montant': montant,
      'devise': devise,
      'statut': statut,
      'stripe_identifiant_paiement': stripeIdentifiantPaiement,
      'rendez_vous': rendezVous,
    };
  }

  bool get estPaye => statut == 'REUSSI' || statut == 'succeeded';
  bool get estEnAttente => statut == 'EN_ATTENTE' || statut == 'pending';
  bool get estEchoue => statut == 'ECHOUE' || statut == 'failed';

  String get labelStatut {
    switch (statut) {
      case 'REUSSI':
      case 'succeeded':
        return 'Payé';
      case 'EN_ATTENTE':
      case 'pending':
        return 'En attente';
      case 'ECHOUE':
      case 'failed':
        return 'Échoué';
      default:
        return statut ?? 'Inconnu';
    }
  }
}
