import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';//Donne accès à kIsWeb

class ApiService {
  //Singleton : une seule instance partagée partout
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;
  Dio get dio => _dio;

  String get hostUrl {//retourne sans /api
    if (kIsWeb) return 'http://localhost:1337';
    return 'http://192.168.1.12:1337';
  }

  String _getBaseUrl() {
    if (kIsWeb) return 'http://localhost:1337/api';
    return 'http://192.168.1.12:1337/api';
  }

  //Constructeur privé appelé une seule fois
  ApiService._internal() {
    final String baseUrl = _getBaseUrl();
    print("DEBUG: API Base URL is set to: $baseUrl");

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(//Intercepteur pour logger les requêtes et réponses
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print("REQUEST: ${options.method} ${options.path}");
          final auth = options.headers['Authorization'];
          print("Token présent : ${auth != null ? 'OUI' : 'NON'}");
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print("RESPONSE: ${response.statusCode}");
          return handler.next(response);
        },
        onError: (error, handler) {
          print("ERROR: ${error.message}");
          return handler.next(error);
        },
      ),
    );
  }

  //Appelé une fois après login, persisté partout
  //Ajoute automatiquement à tous les headers des futures requêtes
  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    print("Token JWT enregistré dans ApiService");
  }

  //Pour logout bech tssir suppression l token
  void clearToken() {
    _dio.options.headers.remove('Authorization');
    print("Token supprimé");
  }

  Future<Response> get(String url) async => await _dio.get(url);
  Future<Response> post(String url, dynamic data) async => await _dio.post(url, data: data);
  Future<Response> put(String url, dynamic data) async => await _dio.put(url, data: data);
  Future<Response> delete(String url) async => await _dio.delete(url);
}