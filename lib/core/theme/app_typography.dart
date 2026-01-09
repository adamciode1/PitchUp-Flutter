import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// PitchUp Typography
/// Inter for body text; Archivo Black for headers
class AppTypography {
  AppTypography._();

  // Header Styles (Archivo Black)
  static TextStyle displayLarge = GoogleFonts.archivoBlack(
    fontSize: 48,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
    letterSpacing: -1.5,
  );

  static TextStyle displayMedium = GoogleFonts.archivoBlack(
    fontSize: 36,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
    letterSpacing: -0.5,
  );

  static TextStyle displaySmall = GoogleFonts.archivoBlack(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
  );

  static TextStyle headlineLarge = GoogleFonts.archivoBlack(
    fontSize: 24,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
  );

  static TextStyle headlineMedium = GoogleFonts.archivoBlack(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
  );

  static TextStyle headlineSmall = GoogleFonts.archivoBlack(
    fontSize: 18,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
  );

  // Body Styles (Inter)
  static TextStyle titleLarge = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static TextStyle titleMedium = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static TextStyle titleSmall = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.grey300,
  );

  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.grey300,
  );

  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.grey400,
  );

  static TextStyle labelLarge = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.white,
    letterSpacing: 0.5,
  );

  static TextStyle labelMedium = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.white,
    letterSpacing: 0.5,
  );

  static TextStyle labelSmall = GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.grey400,
    letterSpacing: 0.5,
  );

  // Special Styles
  static TextStyle button = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.deepTurf,
    letterSpacing: 0.5,
  );

  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.grey500,
  );

  static TextStyle statNumber = GoogleFonts.archivoBlack(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: AppColors.pitchGreen,
  );
}
