sealed class CalculationException implements Exception {
  const CalculationException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class EmptyExpressionException extends CalculationException {
  const EmptyExpressionException() : super('Enter an expression to calculate.');
}

final class InvalidCharacterException extends CalculationException {
  const InvalidCharacterException(this.character, this.position)
    : super('Invalid character "$character" at position ${position + 1}.');

  final String character;
  final int position;
}

final class SyntaxException extends CalculationException {
  const SyntaxException(this.position)
    : super('Invalid expression near position ${position + 1}.');

  final int position;
}

final class DivisionByZeroException extends CalculationException {
  const DivisionByZeroException() : super('Division by zero is undefined.');
}

final class MismatchedParenthesisException extends CalculationException {
  const MismatchedParenthesisException()
    : super('Parentheses are not balanced.');
}
