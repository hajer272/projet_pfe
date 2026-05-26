import 'package:flutter/material.dart';
import 'package:projet_pfe/services/docteur/docteur_service.dart';

class DocteurProvider extends ChangeNotifier {
  final DocteurService _docteurService = DocteurService();

  List<dynamic> _docteurs = [];
  Map<String, dynamic>? _myProfile;
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get docteurs => _docteurs;
  Map<String, dynamic>? get myProfile => _myProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDocteurs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _docteurs = await _docteurService.getDocteurs();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDocteursParCategorie(int categorieId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _docteurs = await _docteurService.getDocteursParCategorie(categorieId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myProfile = await _docteurService.getMyProfile();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
