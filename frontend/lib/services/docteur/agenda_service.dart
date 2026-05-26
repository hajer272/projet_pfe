import '../../core/service/api_service.dart';

class AgendaService {
  final ApiService _apiService = ApiService();

  // Récupérer l'agenda du docteur connecté
  Future<Map<String, dynamic>?> getWeekAgenda(String userId) async {
    try {
      // Le backend (Strapi) a été mis à jour pour renvoyer directement
      // le profil du docteur AVEC son agenda complet (dayplans et time_slots)
      // via la route sécurisée /doctors/me
      final response = await _apiService.get('/docteurs/me');
      print("DEBUG: getWeekAgenda response: ${response.data}");
      
      final data = response.data['data'];
      if (data == null) {
        print("DEBUG: getWeekAgenda - No data found in response");
        return null;
      }

      final weekagendas = data['weekagendas'];
      print("DEBUG: getWeekAgenda - Found ${weekagendas?.length ?? 0} agendas");
      
      if (weekagendas != null && (weekagendas as List).isNotEmpty) {
        return weekagendas.first; 
      }
      
      return null;
    } catch (e) {
      print("❌ Erreur getWeekAgenda : $e");
      return null;
    }
  }

  // NOUVEAU: Pour le PATIENT - Récupérer l'agenda public d'un docteur spécifique
  Future<Map<String, dynamic>?> getDoctorAgendaForPatient(String doctorId) async {
    try {
      final response = await _apiService.get('/docteurs/$doctorId/agenda');
      final weekagendas = response.data['data'];
      
      if (weekagendas != null && (weekagendas as List).isNotEmpty) {
        return weekagendas.first;
      }
      return null;
    } catch (e) {
      print("❌ Erreur getDoctorAgendaForPatient : $e");
      return null;
    }
  }

  // Ajouter un créneau horaire
  Future<bool> addTimeSlot(int dayPlanId, String start, String end) async {
    try {
      final response = await _apiService.post('/time-slots', {
        "data": {
          "startTime": start, // Nom attendu par le contrôleur personnalisé
          "endTime": end,
          "dayplan": dayPlanId,
          "est_actif": true
        }
      });
      print("➕ addTimeSlot status: ${response.statusCode}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ Erreur ajout créneau : $e");
      return false;
    }
  }

  // Supprimer un créneau
  Future<bool> deleteTimeSlot(dynamic slotId) async {
    try {
      final response = await _apiService.delete('/time-slots/$slotId'); // Chemin corrigé
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print("❌ Erreur suppression créneau : $e");
      return false;
    }
  }

  // Initialiser l'agenda via /docteurs/initialiser-agenda
  Future<bool> initializeAgenda(String userId) async {
    try {
      final response = await _apiService.post('/docteurs/initialiser-agenda', {});
      print("✅ initializeAgenda status: ${response.statusCode}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ Erreur initializeAgenda : $e");
      return false;
    }
  }

  // Mettre à jour le type d'une journée (normal, OnCall, Off)
  Future<bool> updateDayType(int dayPlanId, String dayType, {String? notes}) async {
    String mappedType = dayType;
    if (dayType == 'OnCall') mappedType = 'Garde';
    if (dayType == 'Off') mappedType = 'Repos';

    try {
      final response = await _apiService.put('/dayplans/$dayPlanId', { // Chemin corrigé
        "data": {
          "type_journee": mappedType,
          if (notes != null) "notes": notes,
        }
      });
      return response.statusCode == 200;
    } catch (e) {
      print("❌ Erreur updateDayType : $e");
      return false;
    }
  }
}