import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Professional design system for institutional QR scanner app.
class AppTheme {
  AppTheme._();

  // ─── Colors ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0A3D62);
  static const Color primaryLight = Color(0xFF1B6CA8);
  static const Color success = Color(0xFF2ECC71);
  static const Color successDark = Color(0xFF27AE60);
  static const Color danger = Color(0xFFE74C3C);
  static const Color dangerDark = Color(0xFFC0392B);
  static const Color warning = Color(0xFFF39C12);
  static const Color neutralBg = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, successDark],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [danger, dangerDark],
  );

  static LinearGradient get cardHeaderGradient => primaryGradient;

  // ─── Typography ────────────────────────────────────────────────────────────
  static TextStyle get titleLarge => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle get titleMedium => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.5,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      );

  // ─── Spacing (8px grid) ─────────────────────────────────────────────────────
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space18 = 18;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;

  // ─── Radii ─────────────────────────────────────────────────────────────────
  static const double radius8 = 8;
  static const double radius12 = 12;
  static const double radius16 = 16;
  static const double radius20 = 20;
  static const double radius24 = 24;

  // ─── Elevation / Shadows ────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
          spreadRadius: -2,
        ),
        BoxShadow(
          color: primary.withValues(alpha: 0.06),
          blurRadius: 32,
          offset: const Offset(0, 4),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> elevatedShadow(double elevation) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: elevation * 4,
          offset: Offset(0, elevation * 2),
          spreadRadius: -1,
        ),
      ];
}
