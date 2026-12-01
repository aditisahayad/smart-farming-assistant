import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Rural-accessible typography system.
/// Mandate: Body text at least 16 sp, support text scaling up to 200%.
/// Font fallback chain accommodates all 22 scheduled Indian languages plus English.
class AppTypography {
  AppTypography._();

  static const List<String> fontFallbackChain = [
    'NotoSans',
    'NotoSansDevanagari',
    'NotoSansBengali',
    'NotoSansGurmukhi',
    'NotoSansGujarati',
    'NotoSansOriya',
    'NotoSansTamil',
    'NotoSansTelugu',
    'NotoSansKannada',
    'NotoSansMalayalam',
    'NotoNastaliqUrdu',
    'NotoSansOlChiki',
    'NotoSansMeeteiMayek',
    'sans-serif',
  ];

  static TextTheme createTextTheme(Color textColor, Color mutedColor) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.25,
      ),
      displayMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.4,
      ),
      // Minimum 16sp body text as required for low-literacy readability
      bodyLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w500,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: mutedColor,
        fontFamilyFallback: fontFallbackChain,
        height: 1.45,
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: textColor,
        fontFamilyFallback: fontFallbackChain,
        letterSpacing: 0.2,
      ),
    );
  }
}
