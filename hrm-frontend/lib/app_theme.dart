import 'package:flutter/material.dart';

class AppTheme {
  // ===== COLOR PALETTES =====

  // Core Academia
  static const Color charcoal = Color(0xFF2C2B2B);
  static const Color deepTaupe = Color(0xFF3E3A3A);
  static const Color espressoBrown = Color(0x6069A55A);
  static const Color parchment = Color(0xFFF4EFEA);

  // Accents (SUBTLE)
  static const Color mutedPink = Color(0xFFF1C6C6);
  static const Color antiqueGold = Color(0x5A0325FF);

  // ---- Backward compatibility (IMPORTANT) ----
  static const Color pastelPink = mutedPink;
  static const Color cream = parchment;

  // ===== TYPOGRAPHY =====
  static const String serifFont = 'Merriweather';
  static const String sansSerifFont = 'Roboto';

  static final TextTheme baseTextTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: serifFont,
      fontWeight: FontWeight.bold,
      fontSize: 28,
    ),
    headlineMedium: TextStyle(
      fontFamily: serifFont,
      fontWeight: FontWeight.bold,
      fontSize: 24,
    ),
    headlineSmall: TextStyle(
      fontFamily: serifFont,
      fontWeight: FontWeight.bold,
      fontSize: 20,
    ),
    bodyLarge: TextStyle(
      fontFamily: sansSerifFont,
      fontSize: 16,
    ),
    bodyMedium: TextStyle(
      fontFamily: sansSerifFont,
      fontSize: 14,
    ),
    labelLarge: TextStyle(
      fontFamily: sansSerifFont,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.1,
    ),
  );

  // ===== LIGHT THEME =====
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: parchment,
      primaryColor: espressoBrown,
      fontFamily: sansSerifFont,

      textTheme: baseTextTheme.apply(
        bodyColor: charcoal,
        displayColor: charcoal,
      ),

      colorScheme: const ColorScheme.light(
        primary: antiqueGold,
        secondary: mutedPink,
        background: parchment,
        surface: Colors.white,
        onBackground: charcoal,
        onSurface: charcoal,
        error: Colors.red,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: espressoBrown,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: serifFont,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: parchment,
        ),
        iconTheme: IconThemeData(color: parchment),
      ),

      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: espressoBrown,
          foregroundColor: parchment,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: antiqueGold,
        foregroundColor: charcoal,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: TextStyle(color: charcoal.withOpacity(0.6)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: mutedPink, width: 2),
        ),
      ),
    );
  }

  // ===== DARK THEME =====
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deepTaupe,
      primaryColor: charcoal,
      fontFamily: sansSerifFont,

      textTheme: baseTextTheme.apply(
        bodyColor: parchment,
        displayColor: parchment,
      ),

      colorScheme: const ColorScheme.dark(
        primary: antiqueGold,
        secondary: mutedPink,
        background: deepTaupe,
        surface: charcoal,
        onBackground: parchment,
        onSurface: parchment,
        error: Colors.redAccent,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: charcoal,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: serifFont,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: parchment,
        ),
        iconTheme: IconThemeData(color: parchment),
      ),

      cardTheme: CardThemeData(
        color: charcoal,
        elevation: 4,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: antiqueGold,
          foregroundColor: charcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: mutedPink,
        foregroundColor: charcoal,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: charcoal,
        hintStyle: TextStyle(color: parchment.withOpacity(0.6)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: antiqueGold, width: 2),
        ),
      ),
    );
  }
}
