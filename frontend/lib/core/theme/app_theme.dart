import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const primary = Color(0xFF1A3C34); // Deep forest green
  static const primaryDark = Color(0xFF0F2620);
  static const primaryLight = Color(0xFF2C5C50);
  static const accent = Color(0xFFC9A84C); // Gold
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF5B041);
  static const danger = Color(0xFFE07B39); // Muted amber
  static const surface = Color(0xFFF8F7F4); // Warm off-white
  static const cardBg = Color(0xFFFFFFFF);
  
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF8A8A8A);
  
  // Typography
  static TextStyle displayLarge = GoogleFonts.poppins(
    fontSize: 44, fontWeight: FontWeight.w700, letterSpacing: -1.5, height: 1.2, color: textPrimary
  );
  static TextStyle headlineMedium = GoogleFonts.poppins(
    fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1.0, height: 1.1, color: textPrimary
  );
  static TextStyle titleLarge = GoogleFonts.poppins(
    fontSize: 22, fontWeight: FontWeight.w700, color: textPrimary
  );
  static TextStyle titleMedium = GoogleFonts.poppins(
    fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary
  );
  static TextStyle bodyLarge = GoogleFonts.poppins(
    fontSize: 16, fontWeight: FontWeight.w400, color: textPrimary
  );
  static TextStyle bodyMedium = GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary
  );
  static TextStyle bodySmall = GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w400, color: textSecondary
  );
  static TextStyle labelSmall = GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary
  );
  
  // Legacy mappings to prevent immediate breaks during migration
  static TextStyle body = bodyLarge;
  static TextStyle caption = bodySmall;
  
  // Shadows (Removed for performance optimization)
  static List<BoxShadow> cardShadow = [];
  
  static List<BoxShadow> floatingShadow = [];

  // Shapes
  static final BorderRadius radiusSmall = BorderRadius.circular(8);
  static final BorderRadius radiusMedium = BorderRadius.circular(16);
  static final BorderRadius radiusLarge = BorderRadius.circular(24);

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor: surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        surface: surface,
        error: danger,
      ),
      fontFamily: GoogleFonts.poppins().fontFamily,
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.light().textTheme,
      ).copyWith(
        displayLarge: displayLarge,
        headlineMedium: headlineMedium,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelSmall: labelSmall,
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryDark),
      ),
    );
  }
}
