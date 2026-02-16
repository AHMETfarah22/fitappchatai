import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core palette — matched to the EB logo gradient (gold → blue)
  static const Color background = Color(0xFF0D0D0F);     // Deep dark
  static const Color surface = Color(0xFF1A1A20);         // Card surface
  static const Color surfaceLight = Color(0xFF252530);    // Elevated card
  static const Color primary = Color(0xFFFFD600);         // Gold / Amber
  static const Color secondary = Color(0xFF2196F3);       // Electric Blue
  static const Color accent = Color(0xFFFF9800);          // Warm Orange accent
  static const Color textPrimary = Color(0xFFF5F5F5);     // Off-white
  static const Color textSecondary = Color(0xFF9E9EA8);   // Muted grey
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFFA726);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFFD600), Color(0xFFFF9800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFFFFD600), Color(0xFF2196F3)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1A20), Color(0xFF0D0D0F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTextStyles {
  static TextStyle get heading => GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static TextStyle get headingLarge => GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static TextStyle get subheading => GoogleFonts.outfit(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static TextStyle get body => GoogleFonts.outfit(
    fontSize: 14,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodySmall => GoogleFonts.outfit(
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static TextStyle get label => GoogleFonts.outfit(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: AppColors.textSecondary,
  );

  static TextStyle get number => GoogleFonts.outfit(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 100;
}

class AppConfig {
  static const String geminiApiKey = 'AIzaSyC-PcsOyopiJBI-UMEFHAc6gQ5fqbhySFs';
  static const String openRouterApiKey = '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';
  static const String openRouterUrl = 'https://openrouter.ai/api/v1/chat/completions';
}
