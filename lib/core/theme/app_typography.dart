import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Accessible typography scale built with Inter.
abstract final class AppTypography {
  static TextTheme buildTextTheme({
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    final fontFamily = GoogleFonts.inter().fontFamily;
    TextStyle style({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      required Color color,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        color: color,
        letterSpacing: letterSpacing,
      );
    }

    return TextTheme(
      // Screen headings
      headlineMedium: style(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
        color: primaryColor,
      ),
      headlineSmall: style(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: primaryColor,
      ),
      // Section headings
      titleLarge: style(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: primaryColor,
      ),
      titleMedium: style(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryColor,
      ),
      titleSmall: style(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryColor,
      ),
      // Body text
      bodyLarge: style(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryColor,
      ),
      bodyMedium: style(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondaryColor,
      ),
      // Supporting text
      bodySmall: style(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: secondaryColor,
      ),
      // Button labels & chips
      labelLarge: style(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: primaryColor,
      ),
      labelMedium: style(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: primaryColor,
      ),
      labelSmall: style(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: secondaryColor,
      ),
    );
  }
}

