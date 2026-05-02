import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'Components/Color/AppColors.dart';
import 'Components/RootPage.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Forcer l'orientation portrait uniquement
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const HysacamApp());
}

class HysacamApp extends StatelessWidget {
  const HysacamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HYSACAM Alert',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const RootPage(),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: false, // M2 pour une compatibilité maximale
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        background: AppColors.background,
      ),
      // Police système par défaut — à remplacer par GoogleFonts.outfit() si
      // le package google_fonts est ajouté (voir README)
      fontFamily: null,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBarBackground,
        foregroundColor: AppColors.appBarText,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
    );
  }
}