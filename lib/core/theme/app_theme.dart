import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// PitchUp Theme Configuration
/// Dark Mode Primary with custom extensions
class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.deepTurf,
      primaryColor: AppColors.pitchGreen,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.pitchGreen,
        secondary: AppColors.accentOrange,
        surface: AppColors.surfaceSmokeSolid,
        error: AppColors.warningRed,
        onPrimary: AppColors.deepTurf,
        onSecondary: AppColors.white,
        onSurface: AppColors.white,
        onError: AppColors.white,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge,
        displayMedium: AppTypography.displayMedium,
        displaySmall: AppTypography.displaySmall,
        headlineLarge: AppTypography.headlineLarge,
        headlineMedium: AppTypography.headlineMedium,
        headlineSmall: AppTypography.headlineSmall,
        titleLarge: AppTypography.titleLarge,
        titleMedium: AppTypography.titleMedium,
        titleSmall: AppTypography.titleSmall,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.bodyMedium,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.labelLarge,
        labelMedium: AppTypography.labelMedium,
        labelSmall: AppTypography.labelSmall,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.deepTurf,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: AppTypography.headlineMedium,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceSmokeSolid,
        selectedItemColor: AppColors.pitchGreen,
        unselectedItemColor: AppColors.grey500,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        color: AppColors.surfaceSmokeSolid,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.pitchGreen,
          foregroundColor: AppColors.deepTurf,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.pitchGreen,
          side: const BorderSide(color: AppColors.pitchGreen, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.button.copyWith(color: AppColors.pitchGreen),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.pitchGreen,
          textStyle: AppTypography.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceSmokeSolid,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.grey700, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.pitchGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.warningRed, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.grey500),
        labelStyle: AppTypography.labelMedium,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceSmokeSolid,
        selectedColor: AppColors.pitchGreen,
        disabledColor: AppColors.grey700,
        labelStyle: AppTypography.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.grey700,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.pitchGreen,
        linearTrackColor: AppColors.grey700,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.pitchGreen,
        inactiveTrackColor: AppColors.grey700,
        thumbColor: AppColors.pitchGreen,
        overlayColor: AppColors.pitchGreen.withValues(alpha: 0.2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceSmokeSolid,
        contentTextStyle: AppTypography.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.deepTurf,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.surfaceSmokeSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titleTextStyle: AppTypography.headlineMedium,
        contentTextStyle: AppTypography.bodyMedium,
      ),
    );
  }
}

/// Theme extensions for custom properties
extension ThemeDataExtension on ThemeData {
  AppColorsExtension get appColors => extension<AppColorsExtension>()!;
}

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color pitchGreen;
  final Color deepTurf;
  final Color surfaceSmoke;

  const AppColorsExtension({
    required this.pitchGreen,
    required this.deepTurf,
    required this.surfaceSmoke,
  });

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? pitchGreen,
    Color? deepTurf,
    Color? surfaceSmoke,
  }) {
    return AppColorsExtension(
      pitchGreen: pitchGreen ?? this.pitchGreen,
      deepTurf: deepTurf ?? this.deepTurf,
      surfaceSmoke: surfaceSmoke ?? this.surfaceSmoke,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      pitchGreen: Color.lerp(pitchGreen, other.pitchGreen, t)!,
      deepTurf: Color.lerp(deepTurf, other.deepTurf, t)!,
      surfaceSmoke: Color.lerp(surfaceSmoke, other.surfaceSmoke, t)!,
    );
  }
}
