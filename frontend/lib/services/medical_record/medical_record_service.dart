import '../../core/service/api_service.dart';

class MedicalRecordService {
  final ApiService _apiService = ApiService();

  // Récupérer le dossier médical d'un patient (pour le docteur)
  Future<Map<String, dynamic>?> getPatientRecord(dynamic patientId) async {
    try {
      final response = await _apiService.get('/dossier-medicals?filters[patient][id]=$patientId');
      final data = response.data['data'];
      
      if (data != null && (data as List).isNotEmpty) {
        return data.first;
      }
      return null;
    } catch (e) {
      print("❌ Erreur getPatientRecord : $e");
      return null;
    }
  }

  // Récupérer MON dossier médical (pour le patient connecté)
  Future<Map<String, dynamic>?> getMyRecord() async {
    try {
      final response = await _apiService.get('/patients/me?populate=dossier_medical');
      final patientData = response.data['data'] ?? response.data;
      
      // Strapi 5 peut renvoyer une liste ou un objet
      final Map<String, dynamic> actualData = (patientData is List && patientData.isNotEmpty) 
          ? patientData.first 
          : (patientData is Map ? patientData as Map<String, dynamic> : {});
      
      final dossier = actualData['dossier_medical'];
      if (dossier == null) return null;
      
      if (dossier is Map<String, dynamic>) {
        return dossier;
      }
      
      // Si c'est un ID, on le récupère via son ID
      if (dossier is String || dossier is int) {
        final resp = await _apiService.get('/dossier-medicals/$dossier');
        return resp.data['data'] ?? resp.data;
      }
      
      return null;
    } catch (e, stack) {
      print("❌ Erreur getMyRecord détaillée : $e");
      print("Stacktrace : $stack");
      return null;
    }
  }

  // Mettre à jour le dossier médical (historique, allergies)
  Future<bool> updateRecord(dynamic recordId, {String? historique, String? allergies}) async {
    try {
      final response = await _apiService.put('/dossier-medicals/$recordId', {
        "data": {
          if (historique != null) "historique": historique,
          if (allergies != null) "allergies": allergies,
        }
      });
      return response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300;
    } catch (e) {
      print("❌ Erreur updateRecord : $e");
      return false;
    }
  }
}
