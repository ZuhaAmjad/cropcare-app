import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Services/firebase_options.dart';
import 'package:cropcare_app/screens/Auth/login.dart';
import 'package:cropcare_app/screens/Auth/register.dart';
import 'package:cropcare_app/screens/main_screens/dashboard_screen.dart';
import 'package:cropcare_app/screens/Auth/role_selection_screen.dart';
import 'package:cropcare_app/screens/onboarding/onboarding_screen.dart';
import 'package:cropcare_app/screens/onboarding/splash.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:cropcare_app/crop_controller.dart';
import 'package:cropcare_app/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'), // English
        Locale('ur'), // Urdu
      ],
      path: 'assets/lang',
      fallbackLocale: const Locale('en'),
      useOnlyLangCode: true,
      saveLocale: true,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SelectedCropProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CropCare',

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF8FAF5),
            cardColor: Colors.white, // Important
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 0,
            ),
          ),

          // ──────────────────────────────────────────────
          // DARK THEME (This is the key fix)
          // ──────────────────────────────────────────────
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF0F0F0F),
            cardColor: const Color(0xFF1E1E1E), // ← This fixes white cards
            // ignore: deprecated_member_use
            dialogBackgroundColor: const Color(0xFF1E1E1E),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),

          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,

          home: const SplashScreen(),

          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/role': (context) => const RoleSelectionScreen(),
            '/login': (context) => const LoginPage(),
            '/signup': (context) => const RegisterPage(),
            '/dashboard': (context) =>
                const DashboardScreen(farmLat: 0.0, farmLon: 0.0),
          },
        );
      },
    );
  }
}
