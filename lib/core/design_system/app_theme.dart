import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final light = _buildTheme(brightness: Brightness.light);
  static final dark = _buildTheme(brightness: Brightness.dark);

  static ThemeData _buildTheme({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceContainer = isDark
        ? AppColors.darkSurfaceContainer
        : AppColors.lightSurfaceContainer;
    final outline = isDark ? AppColors.darkOutline : AppColors.lightOutline;
    final foreground = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final error = isDark ? AppColors.errorDark : AppColors.errorLight;

    final colorScheme = isDark
        ? ColorScheme.dark(
            primary: AppColors.accent,
            onPrimary: AppColors.onAccent,
            secondary: AppColors.accent,
            onSecondary: AppColors.onAccent,
            error: error,
            onError: AppColors.darkBackground,
            surface: surface,
            onSurface: foreground,
            outline: outline,
            surfaceContainerHighest: surfaceContainer,
          )
        : ColorScheme.light(
            primary: AppColors.accent,
            onPrimary: AppColors.onAccent,
            secondary: AppColors.accentStrong,
            onSecondary: Colors.white,
            error: error,
            onError: AppColors.lightSurface,
            surface: surface,
            onSurface: foreground,
            outline: outline,
            surfaceContainerHighest: surfaceContainer,
          );

    final baseTextTheme = ThemeData(
      brightness: brightness,
      useMaterial3: true,
    ).textTheme;

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: baseTextTheme
          .copyWith(
            displaySmall: baseTextTheme.displaySmall?.copyWith(
              fontSize: AppTypography.display,
              fontWeight: FontWeight.w700,
              height: 1.1,
              letterSpacing: -1.2,
            ),
            headlineMedium: baseTextTheme.headlineMedium?.copyWith(
              fontSize: AppTypography.headline,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
            ),
            titleLarge: baseTextTheme.titleLarge?.copyWith(
              fontSize: AppTypography.title,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
            titleMedium: baseTextTheme.titleMedium?.copyWith(
              fontSize: AppTypography.body,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
            bodyLarge: baseTextTheme.bodyLarge?.copyWith(
              fontSize: AppTypography.body,
              height: 1.5,
            ),
            bodyMedium: baseTextTheme.bodyMedium?.copyWith(
              fontSize: AppTypography.bodySmall,
              height: 1.45,
            ),
            labelLarge: baseTextTheme.labelLarge?.copyWith(
              fontSize: AppTypography.label,
              fontWeight: FontWeight.w600,
            ),
          )
          .apply(bodyColor: foreground, displayColor: foreground),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: outline.withValues(alpha: 0.28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x2,
          vertical: AppSpacing.x2,
        ),
        labelStyle: TextStyle(color: muted),
        hintStyle: TextStyle(color: muted),
        prefixIconColor: muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: outline.withValues(alpha: 0.28)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: colorScheme.secondary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          minimumSize: const Size(56, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x3,
            vertical: AppSpacing.x2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceContainer,
        contentTextStyle: TextStyle(color: foreground),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    );
  }
}
