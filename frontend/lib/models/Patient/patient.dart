class Patient {
  final String id;
  final String? nom;
  final String? firebaseUid;
  final String? fcmToken;
  final String? telephone;
  final String? adresse;

  Patient({
    required this.id,
    this.nom,
    this.firebaseUid,
    this.fcmToken,
    this.telephone,
    this.adresse,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'].toString(),
      nom: json['nom'],
      firebaseUid: json['firebaseUid'],
      fcmToken: json['fcmToken'],
      telephone: json['telephone'] ?? json['phone'],
      adresse: json['adresse'] ?? json['address'],
    );
  }
}