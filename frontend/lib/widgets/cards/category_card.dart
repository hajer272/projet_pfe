import 'package:flutter/material.dart';
import 'package:projet_pfe/core/service/api_service.dart';
import 'package:projet_pfe/models/Categorie/categorie_model.dart';

class CategoryCard extends StatelessWidget {
  final CategorieModel category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    // Reconstruire l'URL de l'image (Strapi renvoie souvent un chemin relatif)
    final imageUrl = category.imageUrl != null
        ? (category.imageUrl!.startsWith('http')
            ? category.imageUrl!
            : '${apiService.hostUrl}${category.imageUrl}')
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 15),
        child: Column(
          children: [
            Container(
              height: 60,
              width: 60,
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.category, color: Color(0xFF0C6A57)),
                      )
                    : const Icon(Icons.category, color: Color(0xFF0C6A57)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
