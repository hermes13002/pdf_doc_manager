import 'package:flutter/material.dart';

/// Core color tokens for the GED warm and welcoming palette.
abstract final class AppColors {
  // Brand & Surfaces (Light)
  static const Color background = Color(0xFFF8F6F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0EDE4);
  static const Color primary = Color(0xFF245C48);
  static const Color primaryDark = Color(0xFF1A4335);
  static const Color primaryLight = Color(0xFF337A61);
  static const Color secondary = Color(0xFFA7B9A5);
  static const Color accent = Color(0xFFDCE8D9);
  static const Color border = Color(0xFFE3E0D6);

  // Text (Light)
  static const Color textPrimary = Color(0xFF252A26);
  static const Color textSecondary = Color(0xFF727870);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Semantic States
  static const Color error = Color(0xFFB83A36);
  static const Color errorSurface = Color(0xFFFAEDEC);
  static const Color warning = Color(0xFF9E6210);
  static const Color warningSurface = Color(0xFFFCF4E6);
  static const Color success = Color(0xFF276749);
  static const Color successSurface = Color(0xFFE6F4EC);

  // Channel Badges
  static const Color whatsapp = Color(0xFF1F7A4C);
  static const Color whatsappSurface = Color(0xFFE6F4EC);
  static const Color email = Color(0xFF2D5F8B);
  static const Color emailSurface = Color(0xFFEAF2F8);

  // Dark Mode Equivalents (warm charcoal + muted forest)
  static const Color darkBackground = Color(0xFF151916);
  static const Color darkSurface = Color(0xFF1E2420);
  static const Color darkSurfaceVariant = Color(0xFF272F2A);
  static const Color darkBorder = Color(0xFF333D36);
  static const Color darkPrimary = Color(0xFF6FAF95);
  static const Color darkPrimaryContainer = Color(0xFF1F4738);
  static const Color darkAccent = Color(0xFF293B31);
  static const Color darkTextPrimary = Color(0xFFF2F0EA);
  static const Color darkTextSecondary = Color(0xFFA3ABA4);
  static const Color darkError = Color(0xFFE2736F);
}

