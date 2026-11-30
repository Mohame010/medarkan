import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const String fontFamily = 'Cairo';

  static TextTheme textTheme(Color textColor) => TextTheme(
    headlineLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 28.0,
      fontWeight: FontWeight.w700,
      color: textColor,
      height: 1.3,
    ),
    headlineMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 22.0,
      fontWeight: FontWeight.w700,
      color: textColor,
      height: 1.35,
    ),
    titleLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: textColor,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: textColor,
      height: 1.4,
    ),
    bodyLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 15.0,
      fontWeight: FontWeight.w400,
      color: textColor,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 13.0,
      fontWeight: FontWeight.w400,
      color: textColor,
      height: 1.5,
    ),
    labelLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 15.0,
      fontWeight: FontWeight.w600,
      color: textColor,
      height: 1.3,
    ),
  );
}
