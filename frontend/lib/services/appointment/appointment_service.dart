import 'package:shared_preferences/shared_preferences.dart';
import '../../core/service/api_service.dart';

class AppointmentService {
  final ApiService _apiService = ApiService();

  Future<bool> createAppointment(Map<String, dynamic> data) async {
    try {
      await _apiService.post('/appointments', {'data': data});
      return true;
    } catch (e) {
      print("Erreur création RDV: $e");
      return false;
    }
  }

  Future<bool> bookAppointment({
    required String doctorId,
    required String timeSlotId,
    required DateTime date,
    String? patientId,
  }) async {
    try {
      // 1. Créer le Rendez-vous dans Strapi (le backend va automatiquement 
      // verrouiller le créneau et trouver le patient via le token)
      final response = await _apiService.post('/appointments', {
        "data": {
          "timeSlotId": timeSlotId,
          "DoctorId": doctorId,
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

  Future<List<dynamic>> getUserAppointments() async {
    try {
      // On utilise la route personnalisée /appointment/my définie sur le backend
      final response = await _apiService.get('/appointment/my');
      return response.data['data'] as List? ?? [];
    } catch (e) {
      print("Erreur récupération RDV : $e");
      return [];
    }
  }

  Future<List<dynamic>> getDoctorAppointments() async {
    try {
      final response = await _apiService.get('/appointment/doctor/my');
      return response.data['data'] as List? ?? [];
    } catch (e) {
      print("Erreur récupération RDV Docteur : $e");
      return [];
    }
  }

  Future<bool> cancelAppointment(String id) async {
    try {
      final response = await _apiService.put('/appointment/$id/cancel', {});
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur annulation RDV : $e");
      return false;
    }
  }

  Future<bool> confirmAppointment(String id) async {
    try {
      final response = await _apiService.put('/appointment/$id/confirm', {});
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur confirmation RDV : $e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> activateAppointment(String id) async {
    try {
      final response = await _apiService.put('/appointment/$id/activate', {});
      if (response.statusCode == 200) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      print("Erreur activation RDV : $e");
      return null;
    }
  }
}
