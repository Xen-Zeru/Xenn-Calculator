import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';
import 'package:xenn_calculator/features/calculator/domain/decimal_math.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_context.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_token.dart';

class ExpressionParser {
  ExpressionParser(
    this._tokens, {
    required this.context,
    this.fractionDigits = kDefaultFractionDigits,
  });

  final List<ExpressionToken> _tokens;
  final ExpressionContext context;
  final int fractionDigits;
  int _index = 0;

  Decimal parse() {
    if (_tokens.length == 1) {
      throw const EmptyExpressionException();
    }
    final value = _parseExpression();
    final remaining = _peek();
    if (remaining.type != TokenType.end) {
      throw SyntaxException(remaining.position);
    }
    return value;
  }

  ExpressionToken _peek() => _tokens[_index];

  ExpressionToken _consume() => _tokens[_index++];

  Decimal _parseExpression() {
    var value = _parseTerm();
    while (true) {
      final type = _peek().type;
      if (type != TokenType.plus && type != TokenType.minus) {
        break;
      }
      final operator = _consume();
      final right = _parseTerm();
      value = operator.type == TokenType.plus ? value + right : value - right;
    }
    return value;
  }

  /// Parses `*` and `/` chains. An operand followed directly by a function,
  /// constant or `(` is an implied multiplication (`2π`, `3sin(30)`,
  /// `(1+2)(3)`) with the same precedence as `×`, evaluated left to right.
  /// Two adjacent numbers (`2 3`) remain a syntax error.
  Decimal _parseTerm() {
    var value = _parseUnary();
    while (true) {
      final type = _peek().type;
      if (type == TokenType.multiply || type == TokenType.divide) {
        _consume();
        final right = _parseUnary();
        value = type == TokenType.multiply
            ? value * right
            : DecimalMath.divide(value, right, fractionDigits: fractionDigits);
      } else if (type == TokenType.identifier || type == TokenType.leftParen) {
        value = value * _parseUnary();
      } else {
        break;
      }
    }
    return value;
  }

  Decimal _parseUnary() {
    final type = _peek().type;
    if (type == TokenType.plus) {
      _consume();
      return _parseUnary();
    }
    if (type == TokenType.minus) {
      _consume();
      return -_parseUnary();
    }

    var value = _parsePower();
    while (_peek().type == TokenType.percent) {
      _consume();
      value = DecimalMath.divide(
        value,
        Decimal.fromInt(100),
        fractionDigits: fractionDigits,
      );
    }
    return value;
  }

  Decimal _parsePower() {
    final base = _parsePrimary();
    if (_peek().type != TokenType.power) {
      return base;
    }
    _consume();
    final exponent = _parseUnary();
    return context.call('pow', [base, exponent]);
  }

  Decimal _parsePrimary() {
    final token = _consume();
    switch (token.type) {
      case TokenType.number:
        return _parsePostfix(token.value!);
      case TokenType.identifier:
        return _parseIdentifier(token);
      case TokenType.leftParen:
        final value = _parseExpression();
        final closing = _peek();
        if (closing.type != TokenType.rightParen) {
          throw const MismatchedParenthesisException();
        }
        _consume();
        return _parsePostfix(value);
      default:
        throw SyntaxException(token.position);
    }
  }

  static const Set<String> _prefixFunctions = {
    'sqrt',
    'sin',
    'cos',
    'tan',
    'ln',
    'log10',
    'exp',
    'abs',
  };

  Decimal _parseIdentifier(ExpressionToken token) {
    final name = token.text!;
    if (_peek().type != TokenType.leftParen) {
      if (_prefixFunctions.contains(name.toLowerCase())) {
        return _parsePostfix(context.call(name, [_parsePrimary()]));
      }
      return _parsePostfix(context.constant(name));
    }

    _consume();
    final arguments = <Decimal>[];
    if (_peek().type != TokenType.rightParen) {
      arguments.add(_parseExpression());
      while (_peek().type == TokenType.comma) {
        _consume();
        arguments.add(_parseExpression());
      }
    }
    final closing = _peek();
    if (closing.type != TokenType.rightParen) {
      throw const MismatchedParenthesisException();
    }
    _consume();
    return _parsePostfix(context.call(name, arguments));
  }

  Decimal _parsePostfix(Decimal value) {
    var result = value;
    while (_peek().type == TokenType.factorial) {
      _consume();
      result = context.call('fact', [result]);
    }
    return result;
  }
}
