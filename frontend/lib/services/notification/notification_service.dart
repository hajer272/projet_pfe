import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Demander la permission (iOS/Android 13+)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User a autorisé les notifications');
      
      // Récupérer le token FCM
      String? token = await _messaging.getToken();
      if (token != null) {
        print('FCM Token: $token');
        // Sauvegarder le token localement pour l'envoyer au backend lors du login/update
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcmToken', token);
      }
    }

    // Gérer les notifications en premier plan
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Notification reçue en premier plan: ${message.notification?.title}');
    });
  }

  // Cette fonction doit être appelée après le login pour mettre à jour le token sur le serveur
  static Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}
