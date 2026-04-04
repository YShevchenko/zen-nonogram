import 'package:flutter/material.dart';

/// App theme (dark only for v1.0)
class AppTheme {
  // Colors (high contrast for gym environment)
  static const Color primary = Color(0xFFFF5722);  // Deep Orange
  static const Color background = Color(0xFF131313);  // Near Black
  static const Color surface = Color(0xFF1C1B1B);
  static const Color surface2 = Color(0xFF201F1F);
  static const Color surface3 = Color(0xFF2A2A2A);
  static const Color text = Color(0xFFE5E2E1);  // Off-white
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color accent = Color(0xFF86CFFF);  // Cyan

  // Grid colors
  static const Color gridFilled = Color(0xFFFF5722);  // Primary
  static const Color gridMarked = Color(0xFF757575);  // Gray
  static const Color gridEmpty = Color(0xFF2A2A2A);  // Dark
  static const Color gridLine = Color(0xFF3D3D3D);
  static const Color gridLineBold = Color(0xFF5D5D5D);

  // Clue colors
  static const Color clueActive = Color(0xFFFFFFFF);
  static const Color clueComplete = Color(0xFF86CFFF);  // Cyan when done
  static const Color clueStrikethrough = Color(0xFF757575);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: Colors.indigo.shade700,
        secondary: Colors.blue.shade700,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo.shade700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primary,
        surface: background,
        onSurface: text,
        secondary: accent,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: primary),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: text,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: text,
        ),
        displayMedium: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: text,
        ),
        titleLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        titleMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: text,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: text,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textSecondary,
        ),
      ),
    );
  }
}
