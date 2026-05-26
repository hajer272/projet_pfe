import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:projet_pfe/core/service/api_service.dart';
import 'package:projet_pfe/models/Paiement/paiement_model.dart';

class PaiementService {
  final ApiService api = ApiService();

  Future<bool> payForAppointment({
    required String token,
    required int rendezVousId,
    required double montant,
    String devise = 'eur',
  }) async {
    api.setToken(token);

    try {
      
      final intentResponse = await api.post('/paiements/creer-intention', {
        'rendezVousId': rendezVousId,
        'montant': montant,
        'devise': devise,
      });

      dynamic responseData = intentResponse.data;
      String? clientSecret;

      if (responseData is Map) {
        clientSecret = responseData['result']?['clientSecret'] ??
            responseData['data']?['clientSecret'] ??
            responseData['clientSecret'];
      }

      if (clientSecret == null) {
        throw Exception('Client secret non trouvé dans la réponse');
      }

      // 2. Initialiser la feuille de paiement Stripe (Payment Sheet)
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Cabinet Médical',
          style: ThemeMode.system,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFF2C2C2A),
            ),
            shapes: PaymentSheetShape(
              borderRadius: 12,
            ),
          ),
        ),
      );

      // 3. Afficher la feuille de paiement
      await Stripe.instance.presentPaymentSheet();
      return true;
    } catch (e) {
      debugPrint('Erreur lors du paiement: $e');
      if (e is StripeException) {
        debugPrint('Erreur Stripe: ${e.error.localizedMessage}');
      }
      return false;
    }
  }

  Future<PaiementModel?> getPaymentStatus({
    required String token,
    required int rendezVousId,
  }) async {
    api.setToken(token);
    try {
      final response = await api.get('/paiements/statut/$rendezVousId');
      dynamic data = response.data;
      if (data is Map) {
        return PaiementModel.fromJson(data['result'] ?? data['data'] ?? data);
      }
      return null;
    } catch (e) {
      debugPrint('Erreur vérification paiement: $e');
      return null;
    }
  }

  Future<bool> waitForPaymentConfirmation({
    required String token,
    required int rendezVousId,
    int maxRetries = 5,
    Duration delay = const Duration(seconds: 2),
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      final payment = await getPaymentStatus(
        token: token,
        rendezVousId: rendezVousId,
      );

      if (payment?.estPaye == true) return true;
      if (payment?.estEchoue == true) return false;

      await Future.delayed(delay);
    }
    return false;
  }
}
