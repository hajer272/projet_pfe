import '../../core/service/api_service.dart';

class DoctorService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>?> getMyProfile() async {
    try {
      final response = await _apiService.get('/doctors/me');
      if (response.data != null && response.data['data'] != null) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      print("Erreur getMyProfile : $e");
      return null;
    }
  }

  Future<List<dynamic>> getDoctors() async {
    try {
      // Votre backend utilise la route personnalisée /api/doctor/all
      final response = await _apiService.get('/doctor/all'); 
      
      // Votre service Strapi renvoie directement une List, pas un objet avec 'data'
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      print("Erreur API Docteur : $e");
      return [];
    }
  }

  Future<List<dynamic>> getDoctorsByCategory(int categoryId) async {
    try {
      final response = await _apiService.get('/doctor/all'); 
      if (response.data is List) {
        // Filtrage côté client car la route /doctor/all ne supporte pas encore le filtrage
        return (response.data as List).where((doc) {
          final categoryData = doc['category'];
          String? docCatId;
          
          if (categoryData is Map) {
            docCatId = categoryData['id']?.toString();
          } else if (categoryData != null) {
            docCatId = categoryData.toString();
          }
          
          return docCatId == categoryId.toString();
        }).toList();
      }
      return [];
    } catch (e) {
      print("Erreur API Docteur : $e");
      return [];
    }
  }
}
