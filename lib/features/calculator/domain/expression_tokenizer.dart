import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_token.dart';

class ExpressionTokenizer {
  const ExpressionTokenizer();

  List<ExpressionToken> tokenize(String input) {
    final tokens = <ExpressionToken>[];
    var index = 0;

    while (index < input.length) {
      final character = input[index];

      if (character == ' ' || character == '\t') {
        index++;
        continue;
      }

      if (_isDigit(character) || character == '.') {
        final start = index;
        var hasDecimalPoint = false;
        while (index < input.length) {
          final current = input[index];
          if (_isDigit(current)) {
            index++;
          } else if (current == '.' && !hasDecimalPoint) {
            hasDecimalPoint = true;
            index++;
          } else {
            break;
          }
        }
        final literal = input.substring(start, index);
        final value = Decimal.tryParse(literal);
        if (value == null) {
          throw InvalidCharacterException(literal, start);
        }
        tokens.add(
          ExpressionToken(TokenType.number, value: value, position: start),
        );
        continue;
      }

      final type = _operatorType(character);
      if (type == null) {
        throw InvalidCharacterException(character, index);
      }
      tokens.add(ExpressionToken(type, position: index));
      index++;
    }

    tokens.add(ExpressionToken(TokenType.end, position: input.length));
    return tokens;
  }

  bool _isDigit(String character) =>
      character.codeUnitAt(0) >= 48 && character.codeUnitAt(0) <= 57;

  TokenType? _operatorType(String character) {
    return switch (character) {
      '+' => TokenType.plus,
      '-' || '−' => TokenType.minus,
      '*' || '×' || '·' => TokenType.multiply,
      '/' || '÷' => TokenType.divide,
      '%' => TokenType.percent,
      '(' => TokenType.leftParen,
      ')' => TokenType.rightParen,
      _ => null,
    };
  }
}
