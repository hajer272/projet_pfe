
import 'package:flutter/material.dart';
import 'package:projet_pfe/services/rendez_vous/rendez_vous_service.dart';

class RdvProvider extends ChangeNotifier {
  final RendezVousService _rdvService = RendezVousService();
  
  String? _selectedSlotId;
  String? _selectedDoctorId;
  String? _selectedType = 'normal';
  String? _notes = '';
  
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _currentReservation;
  List<dynamic> _appointments = [];

  String? get selectedSlotId => _selectedSlotId;
  String? get selectedDoctorId => _selectedDoctorId;
  String? get selectedType => _selectedType;
  String? get notes => _notes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get currentReservation => _currentReservation;
  List<dynamic> get appointments => _appointments;

  void setSelectedSlot(String? id) {
    _selectedSlotId = id;
    notifyListeners();
  }

  void setSelectedDoctor(String? id) {
    _selectedDoctorId = id;
    notifyListeners();
  }

  void setType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void setNotes(String notes) {
    _notes = notes;
    notifyListeners();
  }

  Future<void> fetchUserAppointments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _appointments = await _rdvService.getUserAppointments();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelAppointment(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _rdvService.cancelAppointment(id);
      if (success) {
        await fetchUserAppointments();
      } else {
        _errorMessage = "Erreur lors de l'annulation";
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createReservation({required String token}) async {
    if (_selectedSlotId == null || _selectedDoctorId == null) {
      _errorMessage = "Créneau ou docteur non sélectionné";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _rdvService.createAppointment({
        "timeSlotId": _selectedSlotId,
        "docteurId": _selectedDoctorId,
        "type": _selectedType,
        "notes": _notes,
        "statut_rendez_vous": "PENDING"
      });

      if (response) {
        final appointments = await _rdvService.getUserAppointments();
        if (appointments.isNotEmpty) {
          _currentReservation = appointments.first;
        }
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Erreur lors de la création de la réservation";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      // ✅ Affiche le vrai message d'erreur du backend
      String rawMsg = e.toString();
      // Nettoyer le préfixe "Exception: "
      _errorMessage = rawMsg.startsWith("Exception: ")
          ? rawMsg.substring("Exception: ".length)
          : rawMsg;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void markAsPaid() {
    if (_currentReservation != null) {
      _currentReservation!['est_paye'] = true;
      notifyListeners();
    }
  }

  Future<bool> updateStatusToPaid(String rdvId, String token) async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _rdvService.confirmPayment(rdvId);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _selectedSlotId = null;
    _selectedDoctorId = null;
    _selectedType = 'normal';
    _notes = '';
    _currentReservation = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
