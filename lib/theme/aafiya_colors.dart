import 'package:flutter/material.dart';

class AafiyaColors {
  AafiyaColors._();

  // Brand Primary (Soft Periwinkle -> Sky Blue)
  static const Color primaryStart = Color(0xFF92A3FD);
  static const Color primaryEnd = Color(0xFF9DCEFF);

  // Brand Secondary (Lavender -> Soft Pink)
  static const Color secondaryStart = Color(0xFFC58BF2);
  static const Color secondaryEnd = Color(0xFFEEA4CE);

  // Light Mode Neutrals
  static const Color lightBg = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF7F8F8);
  static const Color lightSurfaceSoft = Color(0xFFF0F4FF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFEBEFF5);
  static const Color lightTextPrimary = Color(0xFF1D1617);
  static const Color lightTextSecondary = Color(0xFF7B6F72);
  static const Color lightTextMuted = Color(0xFFADA4A5);

  // Dark Mode Neutrals
  static const Color darkBg = Color(0xFF0E111B);
  static const Color darkSurface = Color(0xFF181C2C);
  static const Color darkSurfaceSoft = Color(0xFF21263B);
  static const Color darkCard = Color(0xFF181C2C);
  static const Color darkBorder = Color(0xFF282E46);
  static const Color darkTextPrimary = Color(0xFFF4F6FB);
  static const Color darkTextSecondary = Color(0xFFB4B9CE);
  static const Color darkTextMuted = Color(0xFF7D839B);

  // Semantic Accents
  static const Color success = Color(0xFF42D742);
  static const Color warning = Color(0xFFFFD066);
  static const Color danger = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF5CE1E6);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryVerticalGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondaryStart, secondaryEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient primarySoftGradient(bool isDark) => LinearGradient(
        colors: isDark
            ? [
                primaryStart.withValues(alpha: 0.22),
                primaryEnd.withValues(alpha: 0.14),
              ]
            : [
                primaryStart.withValues(alpha: 0.20),
                primaryEnd.withValues(alpha: 0.18),
              ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );

  static LinearGradient secondarySoftGradient(bool isDark) => LinearGradient(
        colors: isDark
            ? [
                secondaryStart.withValues(alpha: 0.22),
                secondaryEnd.withValues(alpha: 0.14),
              ]
            : [
                secondaryStart.withValues(alpha: 0.20),
                secondaryEnd.withValues(alpha: 0.18),
              ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );

  static List<BoxShadow> primaryShadow({double opacity = 0.30}) => [
        BoxShadow(
          color: primaryStart.withValues(alpha: opacity),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> cardShadow(bool isDark) => isDark
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF1D1617).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ];

  // Context helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) => isDark(context) ? darkBg : lightBg;
  static Color card(BuildContext context) =>
      isDark(context) ? darkCard : lightCard;
  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;
  static Color surfaceSoft(BuildContext context) =>
      isDark(context) ? darkSurfaceSoft : lightSurfaceSoft;
  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;
  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;
  static Color textMuted(BuildContext context) =>
      isDark(context) ? darkTextMuted : lightTextMuted;
}
