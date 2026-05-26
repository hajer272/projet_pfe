import 'package:flutter/material.dart';
import '../../services/docteur/docteur_service.dart';
import '../../core/service/api_service.dart';
import '../../views/patient/doctor_booking_view.dart';

class DoctorList extends StatelessWidget {
  final int? limit;
  final String searchQuery;
  final Future<List<dynamic>>? doctorsFuture;
  
  const DoctorList({
    super.key, 
    this.limit, 
    this.searchQuery = "",
    this.doctorsFuture,
  });

  @override
  Widget build(BuildContext context) {
    final String baseUrl = ApiService().hostUrl;// Récupération de l'URL de base depuis ApiService

    return FutureBuilder<List<dynamic>>(
      future: doctorsFuture ?? DocteurService().getDocteurs(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }
        
        final doctors = snapshot.data ?? [];
        
        // Filtrage par recherche (nom, spécialité, catégorie)
        final filteredDoctors = searchQuery.isEmpty 
            ? doctors 
            : doctors.where((doc) {
                final attr = doc['attributes'] ?? doc;
                final name = (attr['nom'] ?? "").toString().toLowerCase();
                final specialite = (attr['specialite'] ?? "").toString().toLowerCase();

                // Catégorie : peut être un Map ou null
                final categoryData = attr['categorie'];
                String categoryName = "";
                if (categoryData is Map) {
                  categoryName = (categoryData['name'] ?? categoryData['nom'] ?? "").toString().toLowerCase();
                } else if (categoryData is String) {
                  categoryName = categoryData.toLowerCase();
                }

                final query = searchQuery.toLowerCase();
                return name.contains(query) || 
                       specialite.contains(query) || 
                       categoryName.contains(query);
              }).toList();

        final displayList = limit != null && filteredDoctors.length > limit! 
            ? filteredDoctors.sublist(0, limit) 
            : filteredDoctors;

        // Aucun résultat trouvé
        if (displayList.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(30.0),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  Text(
                    searchQuery.isEmpty 
                      ? "Aucun médecin disponible" 
                      : "Aucun médecin trouvé pour \"$searchQuery\"",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayList.length,
          itemBuilder: (context, index) {
            final doc = displayList[index];
            final attr = doc['attributes'] ?? doc;
            
            // Gestion de l'URL de l'image
            String? imageUrl;
            if (attr['photo_profil'] != null) {
              if (attr['photo_profil'] is String) {
                imageUrl = attr['photo_profil'].startsWith('http') ? attr['photo_profil'] : baseUrl + attr['photo_profil'];
              } else if (attr['photo_profil']['url'] != null) {
                imageUrl = attr['photo_profil']['url'].startsWith('http') ? attr['photo_profil']['url'] : baseUrl + attr['photo_profil']['url'];
              } else if (attr['photo_profil']['data'] != null) {
                imageUrl = baseUrl + attr['photo_profil']['data']['attributes']['url'];
              }
            }

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DoctorBookingView(doctor: doc),
                    ),
                  );
                },
                leading: CircleAvatar(
                  backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
                  child: imageUrl == null ? const Icon(Icons.person) : null,
                ),
                title: Text(
                  attr['nom'] != null 
                    ? (attr['nom'].toString().startsWith('Dr') 
                        ? (attr['nom'].toString().startsWith('Dr.') ? attr['nom'] : 'Dr. ${attr['nom'].toString().substring(2).trim()}')
                        : 'Dr. ${attr['nom']}')
                    : 'Sans Nom', 
                  style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(attr['specialite'] ?? 'Généraliste'),
                    // Affichage de la catégorie si disponible
                    Builder(builder: (_) {
                      final catData = attr['categorie'];
                      String? catName;
                      if (catData is Map) {
                        catName = catData['nom'] ?? catData['name'];
                      }
                      if (catName == null || catName.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: [
                            const Icon(Icons.local_hospital_outlined, size: 13, color: Colors.teal),
                            const SizedBox(width: 4),
                            Text(
                              catName,
                              style: const TextStyle(fontSize: 11, color: Colors.teal, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          (attr['avgRating'] ?? 0.0).toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "(${attr['reviewsCount'] ?? 0} avis)",
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            );
          },
        );
      },
    );
  }
}
