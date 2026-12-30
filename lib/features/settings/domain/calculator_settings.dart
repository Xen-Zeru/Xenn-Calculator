import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';

/// User preferences that change how expressions are evaluated and shown.
class CalculatorSettings {
  const CalculatorSettings({
    this.angleUnit = AngleUnit.degrees,
    this.fractionDigits = kDefaultFractionDigits,
  });

  static const CalculatorSettings defaults = CalculatorSettings();

  final AngleUnit angleUnit;
  final int fractionDigits;

  CalculatorSettings copyWith({AngleUnit? angleUnit, int? fractionDigits}) {
    return CalculatorSettings(
      angleUnit: angleUnit ?? this.angleUnit,
      fractionDigits: fractionDigits ?? this.fractionDigits,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CalculatorSettings &&
      other.angleUnit == angleUnit &&
      other.fractionDigits == fractionDigits;

  @override
  int get hashCode => Object.hash(angleUnit, fractionDigits);
}
