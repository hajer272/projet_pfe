import '../../core/service/api_service.dart';

class DocteurService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>?> getMyProfile() async {
    try {
      final response = await _apiService.get('/docteurs/me');
      if (response.data != null && response.data['data'] != null) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      print("Erreur getMyProfile : $e");
      return null;
    }
  }

  Future<List<dynamic>> getDocteurs() async {
    try {
      final response = await _apiService.get('/docteurs/liste'); 
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      print("Erreur API Docteur : $e");
      return [];
    }
  }

  Future<List<dynamic>> getDocteursParCategorie(int categorieId) async {
    try {
      final response = await _apiService.get('/docteurs/liste?categoryId=$categorieId'); 
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      print("Erreur API Docteur par catégorie : $e");
      return [];
    }
  }
}
