import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/models/Categorie/categorie_model.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/categorie_provider.dart';
import 'package:projet_pfe/widgets/cards/category_card.dart';
import 'package:projet_pfe/views/home/categories.dart';

class AllCategoriesView extends StatefulWidget {
  const AllCategoriesView({super.key});

  @override
  State<AllCategoriesView> createState() => _AllCategoriesViewState();
}

class _AllCategoriesViewState extends State<AllCategoriesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategorieProvider>().fetchCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      appBar: AppBar(
        title: const Text(
          "Toutes les catégories",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary_color,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<CategorieProvider>(
        builder: (context, categorieProvider, child) {
          if (categorieProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (categorieProvider.errorMessage != null) {
            return const Center(child: Text("Erreur de chargement des catégories"));
          } else if (categorieProvider.categories.isEmpty) {
            return const Center(child: Text("Aucune catégorie disponible"));
          }

          final categories = categorieProvider.categories;

          return GridView.builder(
            padding: const EdgeInsets.all(30),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.75,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return CategoryCard(
                category: categories[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CategoryDetailView(
                        category: categories[index],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
