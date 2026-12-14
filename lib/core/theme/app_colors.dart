import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.digitButton,
    required this.functionButton,
    required this.operatorButton,
    required this.equalsButton,
    required this.equalsForeground,
    required this.displayBackground,
    required this.resultForeground,
    required this.historyDivider,
  });

  final Color digitButton;
  final Color functionButton;
  final Color operatorButton;
  final Color equalsButton;
  final Color equalsForeground;
  final Color displayBackground;
  final Color resultForeground;
  final Color historyDivider;

  static const light = AppColors(
    digitButton: Color(0xFFF1F5F9),
    functionButton: Color(0xFFE0E7FF),
    operatorButton: Color(0xFFC7D2FE),
    equalsButton: Color(0xFFF59E0B),
    equalsForeground: Color(0xFFFFFFFF),
    displayBackground: Color(0xFFF8FAFC),
    resultForeground: Color(0xFF0F172A),
    historyDivider: Color(0xFFE2E8F0),
  );

  static const dark = AppColors(
    digitButton: Color(0xFF1E293B),
    functionButton: Color(0xFF312E81),
    operatorButton: Color(0xFF3730A3),
    equalsButton: Color(0xFFF59E0B),
    equalsForeground: Color(0xFF1F2937),
    displayBackground: Color(0xFF0F172A),
    resultForeground: Color(0xFFF8FAFC),
    historyDivider: Color(0xFF334155),
  );

  @override
  AppColors copyWith({
    Color? digitButton,
    Color? functionButton,
    Color? operatorButton,
    Color? equalsButton,
    Color? equalsForeground,
    Color? displayBackground,
    Color? resultForeground,
    Color? historyDivider,
  }) {
    return AppColors(
      digitButton: digitButton ?? this.digitButton,
      functionButton: functionButton ?? this.functionButton,
      operatorButton: operatorButton ?? this.operatorButton,
      equalsButton: equalsButton ?? this.equalsButton,
      equalsForeground: equalsForeground ?? this.equalsForeground,
      displayBackground: displayBackground ?? this.displayBackground,
      resultForeground: resultForeground ?? this.resultForeground,
      historyDivider: historyDivider ?? this.historyDivider,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      digitButton: Color.lerp(digitButton, other.digitButton, t)!,
      functionButton: Color.lerp(functionButton, other.functionButton, t)!,
      operatorButton: Color.lerp(operatorButton, other.operatorButton, t)!,
      equalsButton: Color.lerp(equalsButton, other.equalsButton, t)!,
      equalsForeground: Color.lerp(
        equalsForeground,
        other.equalsForeground,
        t,
      )!,
      displayBackground: Color.lerp(
        displayBackground,
        other.displayBackground,
        t,
      )!,
      resultForeground: Color.lerp(
        resultForeground,
        other.resultForeground,
        t,
      )!,
      historyDivider: Color.lerp(historyDivider, other.historyDivider, t)!,
    );
  }
}
