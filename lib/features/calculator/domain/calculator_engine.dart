import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_parser.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_tokenizer.dart';
import 'package:xenn_calculator/features/calculator/domain/scientific_context.dart';

class CalculatorEngine {
  const CalculatorEngine({
    this.angleUnit = AngleUnit.degrees,
    this.fractionDigits = kDefaultFractionDigits,
  });

  final AngleUnit angleUnit;
  final int fractionDigits;

  /// Evaluates [expression] using [fractionDigits] + [kGuardDigits] working
  /// digits, then rounds the final value once to [fractionDigits].
  Decimal evaluate(String expression) {
    final workingDigits = fractionDigits + kGuardDigits;
    final tokens = const ExpressionTokenizer().tokenize(expression.trim());
    final context = ScientificContext(
      angleUnit: angleUnit,
      fractionDigits: workingDigits,
    );
    final value = ExpressionParser(
      tokens,
      context: context,
      fractionDigits: workingDigits,
    ).parse();
    return value.round(scale: fractionDigits);
  }
}
