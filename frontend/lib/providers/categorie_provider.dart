import 'package:flutter/material.dart';
import 'package:projet_pfe/models/Categorie/categorie_model.dart';
import 'package:projet_pfe/services/categorie/categorie_service.dart';

class CategorieProvider extends ChangeNotifier {
  final CategorieService _categorieService = CategorieService();

  List<CategorieModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategorieModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _categorieService.getCategories();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
