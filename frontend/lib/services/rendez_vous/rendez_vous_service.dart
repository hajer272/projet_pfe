import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/service/api_service.dart';

class RendezVousService {
  final ApiService _apiService = ApiService();

  Future<bool> createAppointment(Map<String, dynamic> data) async {
    try {
      await _apiService.post('/rendez-vous', {'data': data});
      return true;
    } on DioException catch (e) {
      final serverMsg = e.response?.data?['error']?['message']
          ?? e.response?.data?['message']
          ?? e.message
          ?? "Erreur serveur inconnue";
      print("Erreur création RDV (Dio): $serverMsg");
      throw Exception(serverMsg); // ← on propage le vrai message
    } catch (e) {
      print("Erreur création RDV: $e");
      rethrow;
    }
  }

  Future<bool> bookAppointment({//f de reservation
    required String doctorId,
    required String timeSlotId,
    required DateTime date,
    String? patientId,
  }) async {
    try {
      // 1. Créer le Rendez-vous dans Strapi (le backend va automatiquement 
      // verrouiller le créneau et trouver le patient via le token)
      final response = await _apiService.post('/rendez-vous', {
        "data": {
          "timeSlotId": timeSlotId,
          "docteurId": doctorId,
          "type": "normal",
          "notes": ""
        }
      });

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Erreur réservation : $e");
      return false;
    }
  }

  Future<List<dynamic>> getUserAppointments() async {//f de récupération des RDV de l'utilisateur connecté
    try {
      // On utilise la route personnalisée /appointment/my définie sur le backend
      final response = await _apiService.get('/rendez-vous/mes');
      return response.data['data'] as List? ?? [];
    } catch (e) {
      print("Erreur récupération RDV : $e");
      return [];
    }
  }

  Future<List<dynamic>> getDoctorAppointments() async {//f de récupération des RDV du docteur connecté
    try {
      final response = await _apiService.get('/rendez-vous/docteur/mes');
      return response.data['data'] as List? ?? [];
    } catch (e) {
      print("Erreur récupération RDV Docteur : $e");
      return [];
    }
  }

  Future<bool> cancelAppointment(String id) async {
    try {
      final response = await _apiService.put('/rendez-vous/$id/annuler', {});
      return response.statusCode == 200;
    } on DioException catch (e) {
      final serverMsg = e.response?.data?['error']?['message']
          ?? e.response?.data?['message']
          ?? e.message
          ?? "Erreur serveur inconnue";
      print("Erreur annulation RDV (Dio): $serverMsg");
      throw Exception(serverMsg);
    } catch (e) {
      print("Erreur annulation RDV : $e");
      rethrow;
    }
  }

  Future<bool> confirmAppointment(String id) async {
    try {
      final response = await _apiService.put('/rendez-vous/$id/confirmer', {});
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur confirmation RDV : $e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> activateAppointment(String id) async {
    try {
      final response = await _apiService.put('/rendez-vous/$id/activer', {});
      if (response.statusCode == 200) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      print("Erreur activation RDV : $e");
      return null;
    }
  }

  Future<bool> completeAppointment(String id) async {
    try {
      final response = await _apiService.put('/rendez-vous/$id/terminer', {});
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur finalisation RDV : $e");
      return false;
    }
  }
  Future<bool> updateAppointmentStatus(String id, String status) async {
    try {
      String endpoint = '';
      switch (status) {
        case 'CANCELLED': endpoint = 'annuler'; break;
        case 'CONFIRMED': endpoint = 'confirmer'; break;
        case 'ACTIVATED': endpoint = 'activer'; break;
        case 'COMPLETED': endpoint = 'terminer'; break;
        default: return false;
      }
      
      final response = await _apiService.put('/rendez-vous/$id/$endpoint', {});
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur update status RDV : $e");
      return false;
    }
  }

  Future<bool> confirmPayment(String id) async {
    try {
      final response = await _apiService.put('/paiements/confirmer/$id', {});
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur confirmation paiement RDV : $e");
      return false;
    }
  }
}
