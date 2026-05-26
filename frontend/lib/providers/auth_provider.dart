import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:projet_pfe/core/utils/shared_prefs.dart';
import 'package:projet_pfe/models/Patient/patient.dart';
import 'package:projet_pfe/models/User/user.dart';
import 'package:projet_pfe/models/Docteur/docteur.dart';
import 'package:projet_pfe/services/auth/auth_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SharedPrefs _storage;

  AuthProvider({required SharedPrefs sharedPrefs})
      : _storage = sharedPrefs;

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  dynamic _profil; // Peut être Patient ou Docteur
  String? _token;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  dynamic get profil => _profil;
  String? get token => _token;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;


  Future<void> init() async {//bech taaml lancement et recherche de token sauvegardé localement 
    final savedToken = await _storage.getToken();

    if (savedToken == null){
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    } 

    try {
      _setLoading();
      final result = await _authService.getMe(savedToken);
      _token = savedToken;
      _user = result['user'];
      _profil = result['profile'];
      _status = AuthStatus.authenticated;
      print("DEBUG: AuthProvider.init - Success for ${_user?.userRole}");
    }catch (e){
      print("DEBUG: AuthProvider.init - Error: $e");
      await _storage.deleteToken();
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading();
    try{
      final result = await _authService.login(email, password);
      print("DEBUG: AuthProvider - Result received from AuthService");
      _token = result['token'];
      _user = result['user'];
      _profil = result['profile'];
      _errorMessage = null;
      _status = AuthStatus.authenticated;
      print("DEBUG: AuthProvider - Saving token...");
      if (_token != null) {
        await _storage.saveToken(_token!);
      }
      print("DEBUG: AuthProvider - Notifying listeners...");
      notifyListeners();
      print("DEBUG: AuthProvider - Login process complete, returning true");
      return true;
    } catch (e) {
      print("DEBUG: AuthProvider.login - Catching error: $e");
      _errorMessage = _parseError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    _setLoading();
    try {
      await _authService.register(
        username: username,
        email: email,
        password: password,
        phone: phone,
        address: address,
      );
      _errorMessage = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _setLoading();
    try {
      await _authService.forgotPassword(email);
      _errorMessage = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    String? username,
    String? email,
    String? phone,
    String? address,
  }) async {
    if (_token == null) return false;
    _setLoading();
    try {
      final result = await _authService.updateProfile(
        token: _token!,
        username: username ?? _user?.username,
        email: email ?? _user?.email,
        phone: phone ?? _profil?.telephone,
        address: address ?? _profil?.adresse,
      );
      _user = result['user'];
      _profil = result['profile'];
      _errorMessage = null;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.deleteToken();
    _token = null;
    _user = null;
    _profil = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {//consommation des req apres les erreurs
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading() {//repetition de 3 lignes
    _status = AuthStatus.loading;
    notifyListeners();
  }

  String _parseError(Object e) {
    // ✅ Extraire le vrai message du backend depuis DioException
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map) {
        final serverMsg = data['error']?['message']
            ?? data['message']
            ?? data['error']
            ?? '';
        if (serverMsg is String && serverMsg.isNotEmpty) {
          return serverMsg;
        }
      }
    }
    // Fallback sur le message de l'exception
    final msg = e.toString();
    if (msg.contains('network') || msg.contains('socket') || msg.contains('SocketException')) {
      return 'Erreur de connexion réseau. Vérifiez votre internet.';
    }
    // Nettoyage du préfixe Exception:
    if (msg.startsWith('Exception: ')) return msg.substring('Exception: '.length);
    return msg.isNotEmpty ? msg : 'Une erreur est survenue. Veuillez réessayer.';
  }
}
