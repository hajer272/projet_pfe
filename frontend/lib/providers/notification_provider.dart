import 'package:flutter/material.dart';
import 'package:projet_pfe/services/notification/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  String? _fcmToken;
  bool _isLoading = false;
  String? _errorMessage;

  String? get fcmToken => _fcmToken;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initializeNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      await NotificationService.initialize();
      _fcmToken = await NotificationService.getToken();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> fetchToken() async {
    try {
      _fcmToken = await NotificationService.getToken();
      notifyListeners();
      return _fcmToken;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
}
