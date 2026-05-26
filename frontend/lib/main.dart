import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:projet_pfe/core/theme/app_theme.dart';
import 'package:projet_pfe/core/utils/shared_prefs.dart';
import 'package:projet_pfe/providers/auth_provider.dart';
import 'package:projet_pfe/providers/paiement_provider.dart';
import 'package:projet_pfe/providers/rdv_provider.dart';
import 'package:projet_pfe/providers/avis_provider.dart';
import 'package:projet_pfe/providers/categorie_provider.dart';
import 'package:projet_pfe/providers/chat_provider.dart';
import 'package:projet_pfe/providers/docteur_provider.dart';
import 'package:projet_pfe/providers/dossier_medical_provider.dart';
import 'package:projet_pfe/providers/notification_provider.dart';
import 'package:projet_pfe/views/splash/splash_screen.dart';
import 'firebase_options.dart';
import 'package:projet_pfe/services/notification/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Stripe
  if (!kIsWeb) {
    try {
      Stripe.publishableKey = "pk_test_51TVG8e8TrVA3PnGVmg8SFXPJdasKS6iLu0hmAysMJ2Z9XeYKg4GBGqjdL3j0pzuUBhbUrjCbruoBODBbALxvJPVY00Jp3hXMsg"; 

      await Stripe.instance.applySettings();
    } catch (e) {
      print("Erreur d'initialisation Stripe: $e");
    }
  }

  // On allume Firebase avant de lancer l'application
  final sharedPrefs = SharedPrefs();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.initialize();
    print("Firebase et Notifications initialisés");
  } catch (e) {
    print("Erreur d'initialisation Firebase: $e");
  }
  runApp(MyApp(sharedPrefs: sharedPrefs));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.sharedPrefs});

  final SharedPrefs sharedPrefs;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SharedPrefs>(
          create: (_) => sharedPrefs,
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(sharedPrefs: sharedPrefs)..init(),
        ),
        ChangeNotifierProvider<PaiementProvider>(
          create: (_) => PaiementProvider(),
        ),
        ChangeNotifierProvider<RdvProvider>(
          create: (_) => RdvProvider(),
        ),
        ChangeNotifierProvider<AvisProvider>(
          create: (_) => AvisProvider(),
        ),
        ChangeNotifierProvider<CategorieProvider>(
          create: (_) => CategorieProvider(),
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(),
        ),
        ChangeNotifierProvider<DocteurProvider>(
          create: (_) => DocteurProvider(),
        ),
        ChangeNotifierProvider<DossierMedicalProvider>(
          create: (_) => DossierMedicalProvider(),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(), // appliquer le thème de l'application
        home: SplashScreen(),
      ),
    );
  }
}
