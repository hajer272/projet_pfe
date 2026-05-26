class Docteur {
  final int id;
  final String? nom;
  final String? specialite;
  final String? telephone;
  final String? adresse;
  final String? photoProfil;

  Docteur({
    required this.id,
    this.nom,
    this.specialite,
    this.telephone,
    this.adresse,
    this.photoProfil,
  });

  factory Docteur.fromJson(Map<String, dynamic> json) {
    return Docteur(
      id: json['id'],
      nom: json['nom'],
      specialite: json['specialite'],
      telephone: json['telephone'],
      adresse: json['adresse'],
      photoProfil: json['photo_profil'],
    );
  }
}