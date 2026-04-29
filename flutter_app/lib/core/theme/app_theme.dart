import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Brand colours ────────────────────────────────────────────────────────────
  static const Color pulse = Color(0xFFE85D3A);
  static const Color pulseSoft = Color(0xFFF0A090);
  static const Color ink = Color(0xFF0A0A0F);
  static const Color paper = Color(0xFFF5F2EC);
  static const Color warm = Color(0xFFF0EBE0);
  static const Color muted = Color(0xFF7A7570);
  static const Color gold = Color(0xFFC8A96E);
  static const Color success = Color(0xFF4ADE80);

  static TextTheme _buildTextTheme(Color baseColor) {
    return GoogleFonts.dmSansTextTheme().copyWith(
      displayLarge: GoogleFonts.syne(
        fontSize: 48, fontWeight: FontWeight.w800,
        letterSpacing: -2, color: baseColor,
      ),
      displayMedium: GoogleFonts.syne(
        fontSize: 36, fontWeight: FontWeight.w800,
        letterSpacing: -1.5, color: baseColor,
      ),
      displaySmall: GoogleFonts.syne(
        fontSize: 28, fontWeight: FontWeight.w700,
        letterSpacing: -1, color: baseColor,
      ),
      headlineLarge: GoogleFonts.syne(
        fontSize: 24, fontWeight: FontWeight.w700,
        letterSpacing: -0.5, color: baseColor,
      ),
      headlineMedium: GoogleFonts.syne(
        fontSize: 20, fontWeight: FontWeight.w700,
        color: baseColor,
      ),
      titleLarge: GoogleFonts.dmSans(
        fontSize: 17, fontWeight: FontWeight.w600, color: baseColor,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 16, fontWeight: FontWeight.w400, color: baseColor,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 14, fontWeight: FontWeight.w400, color: baseColor,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 12, fontWeight: FontWeight.w400, color: baseColor,
      ),
      labelSmall: GoogleFonts.dmSans(
        fontSize: 10, fontWeight: FontWeight.w600,
        letterSpacing: 0.1, color: baseColor,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: pulse,
        secondary: ink,
        surface: paper,
        onPrimary: paper,
        onSecondary: paper,
        onSurface: ink,
        error: Color(0xFFDC2626),
      ),
      scaffoldBackgroundColor: paper,
      textTheme: _buildTextTheme(ink),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: ink),
        titleTextStyle: GoogleFonts.syne(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: ink, letterSpacing: -0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: paper,
        selectedItemColor: ink,
        unselectedItemColor: muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: ink.withOpacity(0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: warm,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: pulse, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: paper,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: pulse,
        secondary: paper,
        surface: ink,
        onPrimary: paper,
        onSecondary: ink,
        onSurface: paper,
      ),
      scaffoldBackgroundColor: ink,
      textTheme: _buildTextTheme(paper),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: paper),
        titleTextStyle: GoogleFonts.syne(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: paper,
        ),
      ),
    );
  }
}
