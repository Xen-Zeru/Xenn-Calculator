import 'package:decimal/decimal.dart';

enum TokenType {
  number,
  identifier,
  plus,
  minus,
  multiply,
  divide,
  power,
  percent,
  factorial,
  comma,
  leftParen,
  rightParen,
  end,
}

class ExpressionToken {
  const ExpressionToken(this.type, {this.value, this.text, this.position = 0});

  final TokenType type;
  final Decimal? value;
  final String? text;
  final int position;

  @override
  String toString() {
    final detail = value?.toString() ?? text ?? '';
    return detail.isEmpty ? type.name : '${type.name}($detail)';
  }
}
