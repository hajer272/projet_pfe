import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/constants/app_strings.dart';
import 'package:projet_pfe/models/Categorie/categorie_model.dart';
import 'package:projet_pfe/widgets/cards/category_card.dart';
import 'package:projet_pfe/widgets/lists/doctor_list.dart';
import 'package:projet_pfe/views/home/all_categories.dart';
import 'package:projet_pfe/views/home/categories.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/categorie_provider.dart';
import 'package:projet_pfe/providers/docteur_provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool hasNewNotifications = true; 

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategorieProvider>().fetchCategories();
      context.read<DocteurProvider>().fetchDocteurs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<CategorieProvider>().fetchCategories();
            context.read<DocteurProvider>().fetchDocteurs();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _buildSearchBar(),
                _buildHealthStats(),

                // Categories Section
                _buildSectionHeader(AppStrings.searchCategories, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AllCategoriesView()),
                  );
                }),
                _buildCategoriesList(),

                // Top Doctors Section
                _buildSectionHeader(AppStrings.topDoctors, () {
                  // Optionnel: Voir tous les docteurs
                }),
                
                // Ici, on enlève le SizedBox fixe et on utilise la DoctorList
                // On passe une limite pour n'afficher que les "Top Doctors"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Consumer<DocteurProvider>(
                    builder: (context, docteurProvider, child) {
                      if (docteurProvider.isLoading) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      // Use a dummy Future.value to pass to DoctorList for backward compatibility
                      return DoctorList(
                        doctorsFuture: Future.value(docteurProvider.docteurs),
                        limit: _searchQuery.isEmpty ? 5 : null, 
                        searchQuery: _searchQuery
                      );
                    }
                  ), 
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Bonjour",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              Text(
                "Mon Profil", // À dynamiser avec AuthService plus tard
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary_color,
                ),
              ),
            ],
          ),
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() => hasNewNotifications = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Vous n'avez pas de nouvelles notifications")),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                    ],
                  ),
                  child: const Icon(Icons.notifications_outlined, color: AppColors.primary_color, size: 28),
                ),
              ),
              if (hasNewNotifications)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: const InputDecoration(
            hintText: "Rechercher un médecin, une spécialité...",
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: AppColors.primary_color),
            contentPadding: EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildHealthStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        child: Row(
          children: [
            _buildStatCard(AppStrings.freqCardiaque, "80 bpm", Icons.favorite, Colors.red),
            _buildStatCard(AppStrings.tension, "12/8", Icons.speed, Colors.teal),
            _buildStatCard(AppStrings.poids, "70 kg", Icons.monitor_weight, Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 10, 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: onSeeAll,
            child: const Text(
              "Voir tout",
              style: TextStyle(color: AppColors.primary_color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList() {
    return SizedBox(
      height: 120, // Légèrement plus grand pour le confort
      child: Consumer<CategorieProvider>(
        builder: (context, categorieProvider, child) {
          if (categorieProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (categorieProvider.errorMessage != null) {
            return Center(child: Text("Erreur: ${categorieProvider.errorMessage}"));
          } else if (categorieProvider.categories.isEmpty) {
            return const Center(child: Text("Aucune catégorie trouvée"));
          }

          final categories = categorieProvider.categories;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 20, right: 10),
            itemCount: categories.length > 3 ? 3 : categories.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: CategoryCard(
                  category: categories[index],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CategoryDetailView(category: categories[index]),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
