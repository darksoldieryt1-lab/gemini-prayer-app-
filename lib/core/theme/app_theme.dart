import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color emerald = Color(0xFF0E5A46);
  static const Color emeraldDark = Color(0xFF08392C);
  static const Color gold = Color(0xFFD4AF37);
  static const Color cream = Color(0xFFF8F9F5);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color darkBg = Color(0xFF0B1412);
  static const Color darkCard = Color(0xFF13221E);
  static const Color mutedLight = Color(0xFF5D6B66);
  static const Color mutedDark = Color(0xFF9FB0A9);

  static ThemeData lightTheme() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: cream,
      colorScheme: const ColorScheme.light(
        primary: emerald,
        secondary: gold,
        surface: cardLight,
        onPrimary: Colors.white,
        onSurface: Color(0xFF16241F),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: const Color(0xFF16241F),
        displayColor: const Color(0xFF16241F),
      ),
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE6ECE8)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Color(0xFF16241F),
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF289A7B),
        secondary: gold,
        surface: darkCard,
        onPrimary: Colors.white,
        onSurface: Color(0xFFF2F6F4),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: const Color(0xFFF2F6F4),
        displayColor: const Color(0xFFF2F6F4),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF1F3630)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Color(0xFFF2F6F4),
      ),
    );
  }
}
