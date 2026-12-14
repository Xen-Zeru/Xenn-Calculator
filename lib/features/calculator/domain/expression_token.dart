import 'package:decimal/decimal.dart';

enum TokenType {
  number,
  plus,
  minus,
  multiply,
  divide,
  percent,
  leftParen,
  rightParen,
  end,
}

class ExpressionToken {
  const ExpressionToken(this.type, {this.value, this.position = 0});

  final TokenType type;
  final Decimal? value;
  final int position;

  @override
  String toString() => '${type.name}${value == null ? '' : '($value)'}';
}
