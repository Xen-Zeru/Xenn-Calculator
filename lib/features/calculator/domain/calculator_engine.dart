import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_parser.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_tokenizer.dart';

const int kDefaultFractionDigits = 10;

class CalculatorEngine {
  const CalculatorEngine({this.fractionDigits = kDefaultFractionDigits});

  final int fractionDigits;

  Decimal evaluate(String expression) {
    final tokens = const ExpressionTokenizer().tokenize(expression.trim());
    return ExpressionParser(tokens, fractionDigits: fractionDigits).parse();
  }
}
