import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const fontFamily = 'Inter';
  static const screenTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -.4,
  );
  static const quoteSymbol = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  static const quotePrice = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );
  static const action = TextStyle(fontSize: 13, fontWeight: FontWeight.w500);
  static const navigation = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );

  static const financial = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const light = TextTheme(
    titleLarge: screenTitle,
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: 14),
    bodySmall: TextStyle(fontSize: 12),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  );
}
