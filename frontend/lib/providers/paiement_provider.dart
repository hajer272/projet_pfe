
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:projet_pfe/services/paiement/paiement_services.dart';
import 'package:projet_pfe/models/Paiement/paiement_model.dart';

enum PaiementStatus {
  idle,
  creatingIntent,
  waitingForPayment,
  processing,
  failed,
  successful,
  error,
  cancelled
}

class PaiementProvider extends ChangeNotifier {
  final PaiementService paiementService = PaiementService();
  PaiementStatus _status = PaiementStatus.idle;
  PaiementModel? _currentPayment;
  double _amount = 0.0;
  String _currency = 'eur'; // Changé en eur car c'est souvent par défaut dans Stripe test
  int? _rendezVousId;

  bool _isLoading = false;
  String? _errorMessage;

  PaiementStatus get status => _status;
  PaiementModel? get currentPayment => _currentPayment;
  double get amount => _amount;
  String get currency => _currency;
  int? get rendezVousId => _rendezVousId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isPaimentProcess {
    return _status == PaiementStatus.creatingIntent ||
        _status == PaiementStatus.waitingForPayment ||
        _status == PaiementStatus.processing;
  }

  bool get isPaimentSuccessful => _status == PaiementStatus.successful;
  bool get isPaimentFailed => _status == PaiementStatus.failed;
  bool get isPaimentCancelled => _status == PaiementStatus.cancelled;

  void initPaiment({
    required double amount,
    String currency = 'eur',
    required int rendezVousId,
  }) {
    _amount = amount;
    _currency = currency;
    _rendezVousId = rendezVousId;
    _status = PaiementStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> processPayment({required String token}) async {
    if (_rendezVousId == null) {
      _errorMessage = 'Aucun rendez-vous sélectionné pour le paiement.';
      _status = PaiementStatus.error;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _status = PaiementStatus.creatingIntent;
    _errorMessage = null;
    notifyListeners();

    try {
      _status = PaiementStatus.waitingForPayment;
      notifyListeners();
      
      final success = await paiementService.payForAppointment(
        token: token,
        montant: _amount,
        devise: _currency,
        rendezVousId: _rendezVousId!,
      );

      if (success) {
        _status = PaiementStatus.successful;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _status = PaiementStatus.failed;
        _errorMessage = 'Le paiement a échoué. Veuillez réessayer.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on StripeException catch (e) {
      final error = e.error.localizedMessage ?? 'Une erreur est survenue lors du paiement.';

      if (e.error.code == FailureCode.Canceled) {
        _status = PaiementStatus.cancelled;
        _errorMessage = 'Paiement annulé.';
      } else {
        _status = PaiementStatus.failed;
        _errorMessage = error;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _status = PaiementStatus.error;
      _errorMessage = 'Une erreur inattendue est survenue: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<PaiementModel?> checkPaymentStatus({
    required String token,
    required int rendezVousId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentPayment = await paiementService.getPaymentStatus(
        token: token,
        rendezVousId: rendezVousId,
      );

      if (_currentPayment?.estPaye == true) {
        _status = PaiementStatus.successful;
      } else if (_currentPayment?.estEchoue == true) {
        _status = PaiementStatus.failed;
      } else {
        _status = PaiementStatus.idle;
      }
      _isLoading = false;
      notifyListeners();
      return _currentPayment;
    } catch (e) {
      _status = PaiementStatus.error;
      _errorMessage = 'Erreur lors de la vérification du paiement: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> retryPaiment({required String token}) async {
    return await processPayment(token: token);
  }

  void reset() {
    _status = PaiementStatus.idle;
    _currentPayment = null;
    _amount = 0.0;
    _currency = 'eur';
    _rendezVousId = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}