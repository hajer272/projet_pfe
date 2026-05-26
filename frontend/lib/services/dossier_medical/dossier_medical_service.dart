import '../../core/service/api_service.dart';

class MedicalRecordService {
  final ApiService _apiService = ApiService();

  // Récupérer le dossier médical d'un patient (pour le docteur)
  Future<Map<String, dynamic>?> getPatientRecord(dynamic patientId) async {
    try {
      final response = await _apiService.get('/rendez-vous/dossier-patient/$patientId');
      final data = response.data['data'] ?? response.data;
      
      if (data != null) {
        return data is List ? (data.isNotEmpty ? data.first : null) : data;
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
      final response = await _apiService.get('/patients/moi?populate=dossier_medical');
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

  Future<bool> updateRecord(dynamic recordId, {
    String? historique, 
    String? allergies,
    String? ordonnance,
    String? analyses,
    String? radios,
    String? medicaments,
  }) async {
    try {
      final response = await _apiService.put('/rendez-vous/dossier-patient/$recordId', {
        "data": {
          if (historique != null) "historique": historique,
          if (allergies != null) "allergies": allergies,
          if (ordonnance != null) "ordonnance": ordonnance,
          if (analyses != null) "analyses": analyses,
          if (radios != null) "radios": radios,
          if (medicaments != null) "medicaments": medicaments,
        }
      });
      return response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300;
    } catch (e) {
      print("❌ Erreur updateRecord : $e");
      return false;
    }
  }
}
