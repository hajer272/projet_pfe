import 'package:projet_pfe/core/service/api_service.dart';
import 'package:projet_pfe/models/Category/category_model.dart';

class CategoryService {
  final ApiService _api = ApiService();

  Future<List<CategoryModel>> getCategories() async {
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
        return data.map((item) => CategoryModel.fromJson(item)).toList();
      } else {
        throw Exception("Status code: ${response.statusCode}");
      }
    } catch (e) {
      print("Erreur CategoryService: $e");
      // On propage l'erreur pour qu'elle soit visible dans le FutureBuilder
      throw Exception("Erreur service: $e");
    }
  }
}
