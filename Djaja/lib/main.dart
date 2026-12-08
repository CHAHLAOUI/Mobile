


import 'package:djaj/generated/l10n.dart';
import 'package:djaj/models/auth_state.dart';
import 'package:djaj/services/auth_service.dart';
import 'package:djaj/view_models/Buyer_stataus_View_Model.dart';
import 'package:djaj/view_models/FarmsViewModel.dart';
import 'package:djaj/view_models/UserSearchViewModel.dart';
import 'package:djaj/view_models/client_list_viewmodel.dart';
import 'package:djaj/view_models/farm_list_viewmodel.dart';
import 'package:djaj/view_models/table_viewmodel.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:djaj/views/splash/splash_screen.dart';
import 'package:djaj/view_models/auth_view_model.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/view_models/home_view_model.dart';
import 'package:djaj/view_models/poultry_item_view_model.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// import 'firebase_options.dart';
 

// import 'firebase_options.dart'; // ✅ Si tu utilises Firebase CLI

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 📌 Capture Flutter errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kReleaseMode) {
      // Envoyer les erreurs à un service (ex: Crashlytics)
      // FirebaseCrashlytics.instance.recordFlutterError(details);
    }
  };

  try {
    // ✅ Initialisation de Firebase (avec options si nécessaire)
    await Firebase.initializeApp(
      // options: DefaultFirebaseOptions.currentPlatform, // Décommente si tu utilises firebase_options.dart
    );
    print("✅ Firebase initialized");

    // ✅ Activer App Check (debug pour Android)
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.debug,
        appleProvider: AppleProvider.debug, // إذا كتجرب على iOS استعمل AppleProvider.debug أو AppleProvider.appAttest حسب الحاجة
      );

    // print("✅ Firebase App Check activated");

    // 🔎 Version de Firebase Auth
    print("📱 Firebase Auth version: ${FirebaseAuth.instance.toString()}");

  } catch (e, stack) {
    print("❌ Firebase initialization failed: $e");
    print("📛 Stack trace: $stack");
  }

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => PoultryItemViewModel()),
        ChangeNotifierProvider(create: (_) => UserSearchViewModel()),
        ChangeNotifierProvider(create: (_) => ClientListViewModel()),
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(create: (_) => BuyerViewModel()),
        ChangeNotifierProvider(create: (_) => FarmsViewModel()),
      ],
      child: MaterialApp(
        title: 'Djaj',
        debugShowCheckedModeBanner: false,

        /// 🎨 Light Theme
      //   theme: ThemeData(
      //  brightness: Brightness.dark,
      //     primarySwatch: Colors.orange,
      //     scaffoldBackgroundColor: Colors.black,
      //     appBarTheme: const AppBarTheme(
      //       backgroundColor: Colors.black,
      //       foregroundColor: Color.fromARGB(255, 14, 11, 11),
      //     ),
      //     cardColor: Colors.grey[900],
      //     dividerColor: Colors.grey[700],
      //   ),

      //   /// 🌙 Dark Theme
      //   darkTheme: ThemeData(
      //    brightness: Brightness.dark,
      //     primarySwatch: Colors.orange,
      //     scaffoldBackgroundColor: Colors.black,
      //     appBarTheme: const AppBarTheme(
      //       backgroundColor: Colors.black,
      //       foregroundColor: Color.fromARGB(255, 14, 11, 11),
      //     ),
      //     cardColor: Colors.grey[900],
      //     dividerColor: Colors.grey[700],
      //   ),

        // themeMode: ThemeMode.dark,

        // Avoid navigation errors on hot reload
        builder: (context, child) {
          return child ?? const SizedBox.shrink();
        },

        locale: const Locale('ar'), // Set default locale to English
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,

        home: const SplashScreen(),
      ),
    );
  }
}

