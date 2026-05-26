import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/service/api_service.dart';
import 'package:projet_pfe/models/Categorie/categorie_model.dart';
import 'package:projet_pfe/services/docteur/docteur_service.dart';
import 'package:projet_pfe/views/patient/doctor_booking_view.dart';

class CategoryDetailView extends StatelessWidget {
  final CategorieModel category;

  const CategoryDetailView({super.key, required this.category});

  String _formatUrl(String? url, String hostUrl) {
    if (url == null) return '';
    if (url.startsWith('http')) return url;
    return '$hostUrl$url';
  }

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final hostUrl = apiService.hostUrl;
    final mainImageUrl = _formatUrl(category.imageUrl, hostUrl);

    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: CustomScrollView(
        slivers: [
          // Header with Main Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.primary_color,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                category.nom,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 10)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (mainImageUrl.isNotEmpty)
                    Image.network(
                      mainImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.category, size: 100, color: Colors.white24),
                    )
                  else
                    Container(color: AppColors.primary_color),
                  // Gradient overlay for better text visibility
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "À propos de cette spécialité",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary_color,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Découvrez les informations et les infrastructures liées à cette spécialité médicale. Nos experts sont là pour vous accompagner.",
                    style: TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                  const SizedBox(height: 30),
                  
                  // Doctors in this category
                  const Text(
                    "Nos Médecins Spécialistes",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary_color,
                    ),
                  ),
                  const SizedBox(height: 15),
                  FutureBuilder<List<dynamic>>(
                    future: DocteurService().getDocteursParCategorie(category.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text("Aucun médecin disponible dans cette spécialité.", style: TextStyle(color: Colors.grey)),
                        );
                      }
                      
                      final doctors = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: doctors.length,
                        itemBuilder: (context, index) {
                          final doc = doctors[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(10),
                              leading: CircleAvatar(
                                radius: 30,
                                backgroundColor: AppColors.primary_color.withOpacity(0.1),
                                backgroundImage: doc['photo_profil'] != null 
                                  ? NetworkImage(_formatUrl(doc['photo_profil'] is Map ? doc['photo_profil']['url'] : doc['photo_profil'], hostUrl)) 
                                  : null,
                                child: doc['photo_profil'] == null ? const Icon(Icons.person) : null,
                              ),
                              title: Text("Dr. ${doc['nom'] ?? 'Nom inconnu'}", style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(doc['specialite'] ?? category.nom),
                              trailing: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DoctorBookingView(doctor: doc),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary_color,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                ),
                                child: const Text("Prendre RDV", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DoctorBookingView(doctor: doc),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                  
                  if (category.galerie.isNotEmpty) ...[
                    const Text(
                      "Galerie de Spécialité",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary_color,
                      ),
                    ),
                    const SizedBox(height: 15),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: category.galerie.length,
                      itemBuilder: (context, index) {
                        final galleryUrl = _formatUrl(category.galerie[index], hostUrl);
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.network(
                            galleryUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported),
                                ),
                          ),
                        );
                      },
                    ),
                  ] else
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          "Aucune image dans la galerie pour le moment.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
