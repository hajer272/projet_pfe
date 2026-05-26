import 'package:projet_pfe/core/service/api_service.dart';
import 'package:projet_pfe/models/Patient/patient.dart';
import 'package:projet_pfe/models/User/user.dart';
import 'package:projet_pfe/models/Docteur/docteur.dart';



class AuthService {
  final ApiService api = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async{//map traj3 7aja w void ma trj3 chy 
    final response = await api.dio.post("/auth/login", data:{//reponse fl postman
      "email": email,
      "password": password
    });
    final data = response.data;
    final token = data['token'];
    final user = User.fromJson(data['user']);//y3ayet lel class li fl model w y3ayet lel fromjson


    api.setToken(token);
    final meResponse = await api.get("/auth/me");
    final meData = meResponse.data;
    
    print("DEBUG: meData['user'] = ${meData['user']}");
    User loggedUser = User.fromJson(meData['user']);
    print("DEBUG: loggedUser.userRole = ${loggedUser.userRole}");
    
    dynamic profile;
    if (loggedUser.userRole == 'doctor') {
      print("DEBUG: Detected DOCTOR role");
      profile = meData['profile'] != null ? Docteur.fromJson(meData['profile']) : null; 
    } else {
      print("DEBUG: Detected PATIENT/OTHER role");
      profile = meData['profile'] != null ? Patient.fromJson(meData['profile']) : null;
    }

    print("DEBUG: Returning from login service");
    return {
      "token": token,
      "user": loggedUser,
      "profile": profile,
    };

    
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? address,
    String? phone,
  }) async {
    await api.post("/auth/register",{
      "username": username,
      "email": email,
      "password": password,
      "address": address,
      "phone": phone,
    });
  }

  Future<void> forgotPassword(String email) async {
    await api.post("/auth/forgot-password", {
      "email": email,
    });
  }

  Future<void> resetPassword(String token, String newPassword) async {
    await api.post("/auth/reset-password", {
      "token": token,
      "password": newPassword,
    });
  }

  Future<void> changePassword(String token, String oldPassword, String newPassword) async {
    api.setToken(token);//lezm ykoun connecté
    await api.post("/auth/change-password", {
      "current_password": oldPassword,
      "new_password": newPassword,
    });
  }

  Future<Map<String, dynamic>> getMe(String token) async {
    api.setToken(token);
    final response = await api.get("/auth/me");
    final data = response.data;
    
    User user = User.fromJson(data['user']);
    dynamic profile;
    
    if (user.userRole == 'doctor') {
      profile = data['profile'] != null ? Docteur.fromJson(data['profile']) : null;
    } else {
      profile = data['profile'] != null ? Patient.fromJson(data['profile']) : null;
    }
    
    return {
      "user": user,
      "profile": profile,
    };
  }

  Future <Map<String, dynamic>> updateProfile({
    required String token,
    String? username,
    String? email,
    String? address,
    String? phone,
  }) async {
    api.setToken(token);
    final response = await api.put("/auth/profile", {
      "username": username ?? '',
      "email": email ?? '',
      "address": address ?? '',
      "phone": phone ?? '',
    });
    final data = response.data;
    
    User user = User.fromJson(data['user']);
    dynamic profile;
    
    if (user.userRole == 'doctor') {
      profile = data['profile'] != null ? Docteur.fromJson(data['profile']) : null;
    } else {
      profile = data['profile'] != null ? Patient.fromJson(data['profile']) : null;
    }

    return {
      "user": user,
      "profile": profile,
    };
  }

  Future<bool> deleteAccount() async {
    try {
      final response = await api.delete("/auth/delete-account");
      if (response.statusCode == 200) {
        api.clearToken();
        return true;
      }
      return false;
    } catch (e) {
      print("Erreur suppression compte: $e");
      return false;
    }
  }
}