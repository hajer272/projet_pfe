import 'package:dio/dio.dart';
import '../../core/service/api_service.dart';

class ReviewService {
  final ApiService _api = ApiService();

  Future<bool> createReview({
    required int note,
    required String commentaire,
    required int patientId,
    required int doctorId,
    required int appointmentId,
  }) async {
    try {
      final response = await _api.post('/reviews', {
        'data': {
          'note': note,
          'commentaire': commentaire,
          'patient': patientId,
          'doctor': doctorId,
          'appointment': appointmentId,
        }
      });
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Erreur création avis: $e");
      return false;
    }
  }

  Future<List<dynamic>> getDoctorReviews(int doctorId) async {
    try {
      final response = await _api.get('/reviews?filters[doctor][id]=\$doctorId&populate=patient');
      if (response.statusCode == 200) {
        return response.data['data'];
      }
      return [];
    } catch (e) {
      print("Erreur récupération avis: $e");
      return [];
    }
  }
}
