import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';

enum CalculationMode { standard, scientific, statistics }

class CalculationEntry {
  const CalculationEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.mode,
    required this.isFavorite,
    required this.hasError,
    required this.createdAt,
    this.angleUnit,
  });

  final String id;
  final String expression;
  final String result;
  final CalculationMode mode;
  final bool isFavorite;
  final bool hasError;
  final DateTime createdAt;

  /// Angle unit the expression was evaluated in, for trigonometric input.
  final AngleUnit? angleUnit;
}
