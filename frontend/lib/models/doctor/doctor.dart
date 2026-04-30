class Doctor {
  final int id;
  final String? nom;
  final String? speciality;
  final String? phone;
  final String? address;
  final String? photoProfile;

  Doctor({
    required this.id,
    this.nom,
    this.speciality,
    this.phone,
    this.address,
    this.photoProfile,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      nom: json['nom'],
      speciality: json['speciality'],
      phone: json['phone'],
      address: json['address'],
      photoProfile: json['photoProfile'],
    );
  }
}