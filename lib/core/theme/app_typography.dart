import 'package:flutter/material.dart';

class AppTypography {
  const AppTypography._();

  static const String mathFontFamily = 'monospace';

  static const TextStyle mathDisplay = TextStyle(
    fontFamily: mathFontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  static const TextStyle mathExpression = TextStyle(
    fontFamily: mathFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle buttonFunction = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
}
