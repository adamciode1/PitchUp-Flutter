import 'package:flutter/material.dart';

/// PitchUp Color Palette
/// Core Aesthetic: Dark Mode Primary with high-contrast neon accents
class AppColors {
  AppColors._();

  // Primary Colors
  /// Pitch Green (0xFF39FF14): Primary Action buttons, "Join" swipes
  static const Color pitchGreen = Color(0xFF39FF14);

  /// Deep Turf (0xFF0F172A): Scaffold background
  static const Color deepTurf = Color(0xFF0F172A);

  /// Surface Smoke (0x801E293B): Translucent card backgrounds
  static const Color surfaceSmoke = Color(0x801E293B);

  /// Surface Smoke Solid: For non-translucent uses
  static const Color surfaceSmokeSolid = Color(0xFF1E293B);

  // Secondary Colors
  static const Color accentOrange = Color(0xFFFF6B35);
  static const Color warningRed = Color(0xFFFF3B30);
  static const Color successGreen = Color(0xFF30D158);
  static const Color infoBlue = Color(0xFF0A84FF);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey100 = Color(0xFFF1F5F9);
  static const Color grey200 = Color(0xFFE2E8F0);
  static const Color grey300 = Color(0xFFCBD5E1);
  static const Color grey400 = Color(0xFF94A3B8);
  static const Color grey500 = Color(0xFF64748B);
  static const Color grey600 = Color(0xFF475569);
  static const Color grey700 = Color(0xFF334155);
  static const Color grey800 = Color(0xFF1E293B);
  static const Color grey900 = Color(0xFF0F172A);
  static const Color black = Color(0xFF000000);

  // Gradient Colors
  static const LinearGradient pitchGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pitchGreen, Color(0xFF00D4AA)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x001E293B),
      Color(0xCC1E293B),
    ],
  );

  // Team Colors for match visualization
  static const Color teamA = Color(0xFF39FF14);
  static const Color teamB = Color(0xFF0A84FF);
}
