class Patient {
  final int id;
  final String? nom;//? yaani ynajm ukoun null
  final String? firebaseUid;
  final String? fcmToken;
  final String? phone;
  final String? address;

  Patient({
    required this.id,
    this.nom,
    this.firebaseUid,
    this.fcmToken,
    this.phone,
    this.address,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      nom: json['nom'],
      firebaseUid: json['firebaseUid'],
      fcmToken: json['fcmToken'],
      phone: json['phone'],
      address: json['address'],
    );
  }
}