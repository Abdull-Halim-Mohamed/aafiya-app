import 'package:flutter/material.dart';
import 'aafiya_colors.dart';

class AafiyaTheme {
  AafiyaTheme._();

  static ThemeData light({bool isArabic = false}) {
    final fontFamily = isArabic ? 'sans-serif' : 'sans-serif';
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AafiyaColors.lightBg,
      fontFamily: fontFamily,
      colorScheme: const ColorScheme.light(
        primary: AafiyaColors.primaryStart,
        secondary: AafiyaColors.secondaryStart,
        surface: AafiyaColors.lightCard,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AafiyaColors.lightTextPrimary,
        error: AafiyaColors.danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AafiyaColors.lightTextPrimary,
        iconTheme: IconThemeData(color: AafiyaColors.lightTextPrimary),
      ),
      dividerColor: AafiyaColors.lightBorder,
      cardColor: AafiyaColors.lightCard,
      textTheme: _buildTextTheme(
        AafiyaColors.lightTextPrimary,
        AafiyaColors.lightTextSecondary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static ThemeData dark({bool isArabic = false}) {
    final fontFamily = isArabic ? 'sans-serif' : 'sans-serif';
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AafiyaColors.darkBg,
      fontFamily: fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: AafiyaColors.primaryStart,
        secondary: AafiyaColors.secondaryStart,
        surface: AafiyaColors.darkCard,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AafiyaColors.darkTextPrimary,
        error: AafiyaColors.danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AafiyaColors.darkTextPrimary,
        iconTheme: IconThemeData(color: AafiyaColors.darkTextPrimary),
      ),
      dividerColor: AafiyaColors.darkBorder,
      cardColor: AafiyaColors.darkCard,
      textTheme: _buildTextTheme(
        AafiyaColors.darkTextPrimary,
        AafiyaColors.darkTextSecondary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AafiyaColors.darkSurfaceSoft,
        contentTextStyle: const TextStyle(color: AafiyaColors.darkTextPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: primary,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: primary,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: secondary,
        height: 1.45,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
    );
  }
}
