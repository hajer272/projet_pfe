import 'package:projet_pfe/core/service/api_service.dart';
import 'package:projet_pfe/models/Categorie/categorie_model.dart';

class CategorieService {
  final ApiService _api = ApiService();

  Future<List<CategorieModel>> getCategories() async {
    try {
      final response = await _api.get("/categories?populate=*");
      print("DEBUG: Status categories: ${response.statusCode}");

      if (response.statusCode == 200) {
        final dynamic body = response.data;
        List<dynamic> data = [];

        // Gestion de la structure Strapi (avec ou sans l'enveloppe 'data')
        if (body is Map && body.containsKey('data')) {
          data = body['data'];
        } else if (body is List) {
          data = body;
        }

        print("DEBUG: Nombre de catégories brutes: ${data.length}");
        return data.map((item) => CategorieModel.fromJson(item)).toList();
      } else {
        throw Exception("Status code: ${response.statusCode}");
      }
    } catch (e) {
      print("Erreur CategorieService: $e");
      throw Exception("Erreur service: $e");
    }
  }
}
