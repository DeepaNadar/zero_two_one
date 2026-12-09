import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const financial = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const light = TextTheme(
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: 14),
    bodySmall: TextStyle(fontSize: 12),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  );
}
