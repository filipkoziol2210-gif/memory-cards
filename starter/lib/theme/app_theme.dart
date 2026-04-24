import 'package:flutter/material.dart';

class AppTheme {
  static const Color mySeedColor = Color(0xFF6366F1);
  static const Color lightBg = Color(0xFFF1F5F9);
  static const Color darkBg = Color(0xFF0F172A);

  static ThemeData _baseTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: mySeedColor,
      brightness: brightness,
      primary: isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
      // Surface is the color of the "Paper" (Cards/Search bars)
      surface: isDark ? const Color(0xFF1E293B) : Colors.white,
      // onSurface is the color of the TEXT on that paper
      onSurface: isDark ? Colors.white : const Color(0xFF1E293B),
    ).copyWith(
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? darkBg : lightBg,

      // --- THE FIX FOR SEARCH/TEXT CONTRAST ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,

        hintStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black,
        ),
        labelStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black,
        ),
        // Active text color is handled by the overall textTheme
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),

      // Ensure global text contrast
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: isDark ? Colors.white : const Color(0xFF1E293B)),
        bodyMedium: TextStyle(color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ?  Colors.white : Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
          ),
        ),
      ),


    );
  }

  static ThemeData get lightTheme => _baseTheme(Brightness.light);
  static ThemeData get darkTheme => _baseTheme(Brightness.dark);
}