import 'package:flutter/material.dart';
import 'package:projet_pfe/services/dossier_medical/dossier_medical_service.dart';

class DossierMedicalProvider extends ChangeNotifier {
  final MedicalRecordService _recordService = MedicalRecordService();

  Map<String, dynamic>? _currentRecord;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get currentRecord => _currentRecord;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMyRecord() async {
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(() => notifyListeners());

    try {
      _currentRecord = await _recordService.getMyRecord();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPatientRecord(dynamic patientId) async {
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(() => notifyListeners());

    try {
      _currentRecord = await _recordService.getPatientRecord(patientId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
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
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(() => notifyListeners());

    try {
      final success = await _recordService.updateRecord(
        recordId,
        historique: historique,
        allergies: allergies,
        ordonnance: ordonnance,
        analyses: analyses,
        radios: radios,
        medicaments: medicaments,
      );

      if (success) {
        // Mettre à jour l'état local avec les nouvelles données
        if (_currentRecord != null) {
          if (historique != null) _currentRecord!['historique'] = historique;
          if (allergies != null) _currentRecord!['allergies'] = allergies;
          if (ordonnance != null) _currentRecord!['ordonnance'] = ordonnance;
          if (analyses != null) _currentRecord!['analyses'] = analyses;
          if (radios != null) _currentRecord!['radios'] = radios;
          if (medicaments != null) _currentRecord!['medicaments'] = medicaments;
        }
      } else {
        _errorMessage = "Erreur lors de la mise à jour du dossier.";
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
