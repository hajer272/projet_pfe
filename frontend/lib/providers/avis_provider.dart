import 'package:flutter/material.dart';
import 'package:projet_pfe/services/avis/avis_service.dart';

class AvisProvider extends ChangeNotifier {
  final ReviewService _avisService = ReviewService();
  
  List<dynamic> _doctorReviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get doctorReviews => _doctorReviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDoctorReviews(int doctorId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _doctorReviews = await _avisService.getDoctorReviews(doctorId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitReview({
    required int note,
    required String commentaire,
    required int patientId,
    required int doctorId,
    required int appointmentId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _avisService.createReview(
        note: note,
        commentaire: commentaire,
        patientId: patientId,
        doctorId: doctorId,
        appointmentId: appointmentId,
      );
      
      if (success) {
        // Refresh reviews after successful submission
        await fetchDoctorReviews(doctorId);
      } else {
        _errorMessage = "Erreur lors de l'envoi de l'avis.";
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
