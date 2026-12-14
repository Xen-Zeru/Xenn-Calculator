import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_token.dart';

class ExpressionParser {
  ExpressionParser(this._tokens, {this.fractionDigits = 10});

  final List<ExpressionToken> _tokens;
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

  Decimal _parseTerm() {
    var value = _parseUnary();
    while (true) {
      final type = _peek().type;
      if (type != TokenType.multiply && type != TokenType.divide) {
        break;
      }
      final operator = _consume();
      final right = _parseUnary();
      value = operator.type == TokenType.multiply
          ? value * right
          : _divide(value, right);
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

    var value = _parsePrimary();
    while (_peek().type == TokenType.percent) {
      _consume();
      value = _divide(value, Decimal.fromInt(100));
    }
    return value;
  }

  Decimal _parsePrimary() {
    final token = _consume();
    switch (token.type) {
      case TokenType.number:
        return token.value!;
      case TokenType.leftParen:
        final value = _parseExpression();
        final closing = _peek();
        if (closing.type != TokenType.rightParen) {
          throw const MismatchedParenthesisException();
        }
        _consume();
        return value;
      default:
        throw SyntaxException(token.position);
    }
  }

  Decimal _divide(Decimal left, Decimal right) {
    if (right == Decimal.zero) {
      throw const DivisionByZeroException();
    }
    final quotient = left / right;
    if (quotient.hasFinitePrecision) {
      return quotient.toDecimal();
    }
    return quotient
        .toDecimal(scaleOnInfinitePrecision: fractionDigits + 1)
        .round(scale: fractionDigits);
  }
}
