import 'package:flutter/material.dart';

class AppColors {
  // Primary branding colors
  static const Color primaryGreen = Color(0xFF98D133); // The vibrant leaf green
  static const Color primaryDark = Color(0xFF2D3436); // For main headings

  // Backgrounds
  static const Color bgSageLight = Color(0xFFE9F5E1); // Pale sage background
  static const Color cardCream = Color(0xFFF8F9FA); // Warm white for cards

  // Accents and UI elements
  static const Color inputFill = Color(
    0xFFF2F2F7,
  ); // Light grey for text fields
  static const Color borderGrey = Color(0xFFE5E5EA); // Subtle borders
  static const Color textSecondary = Color(0xFF8E8E93); // Muted text
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primaryGreen,
      scaffoldBackgroundColor: AppColors.bgSageLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        primary: AppColors.primaryGreen,
        surface: AppColors.cardCream,
      ),

      // Text Theme - Matching the modern rounded look
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.bold,
          fontSize: 28,
        ),
        bodyMedium: TextStyle(color: AppColors.primaryDark, fontSize: 16),
      ),

      // Card Theme for that "Pop-up" container effect

      // Input Decoration (Text Fields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.borderGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 4,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
