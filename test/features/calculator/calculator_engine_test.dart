import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/core/utils/number_formatter.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_engine.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_token.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_tokenizer.dart';

void main() {
  const engine = CalculatorEngine();

  void expectValue(String expression, String expected) {
    expect(
      engine.evaluate(expression),
      Decimal.parse(expected),
      reason: expression,
    );
  }

  group('CalculatorEngine reference values', () {
    test('addition and precedence', () {
      expectValue('2+2', '4');
      expectValue('1+2*3', '7');
      expectValue('(1+2)*3', '9');
      expectValue('10-3-2', '5');
      expectValue('8/2/2', '2');
      expectValue('100/(5*5)', '4');
    });

    test('decimal arithmetic is exact', () {
      expectValue('0.1+0.2', '0.3');
      expectValue('1.5*2', '3');
      expectValue('0.3-0.1', '0.2');
      expectValue('.5+.5', '1');
    });

    test('division rounds non-terminating results to ten places', () {
      expectValue('1/4', '0.25');
      expectValue('1/3', '0.3333333333');
      expectValue('2/3', '0.6666666667');
      expectValue('1/7', '0.1428571429');
      expectValue('10/3', '3.3333333333');
      expectValue('-1/3', '-0.3333333333');
    });

    test('unary signs and postfix percent', () {
      expectValue('-3+5', '2');
      expectValue('-(2+3)', '-5');
      expectValue('5--3', '8');
      expectValue('50%', '0.5');
      expectValue('200*10%', '20');
      expectValue('(1+1)%', '0.02');
    });

    test('large integers keep full precision', () {
      expectValue('99999999999999999999+1', '100000000000000000000');
    });

    test('surrounding whitespace is ignored', () {
      expectValue(' 1 + 2 ', '3');
      expectValue('\t(2+3)\t', '5');
    });
  });

  group('CalculatorEngine error handling', () {
    test('empty input', () {
      expect(
        () => engine.evaluate(''),
        throwsA(isA<EmptyExpressionException>()),
      );
      expect(
        () => engine.evaluate('   '),
        throwsA(isA<EmptyExpressionException>()),
      );
    });

    test('division by zero is typed, never a crash', () {
      expect(
        () => engine.evaluate('1/0'),
        throwsA(isA<DivisionByZeroException>()),
      );
      expect(
        () => engine.evaluate('1/(2-2)'),
        throwsA(isA<DivisionByZeroException>()),
      );
      expect(
        () => engine.evaluate('1/(0)'),
        throwsA(isA<DivisionByZeroException>()),
      );
    });

    test('incomplete expressions', () {
      expect(() => engine.evaluate('1+'), throwsA(isA<SyntaxException>()));
      expect(() => engine.evaluate('1++'), throwsA(isA<SyntaxException>()));
      expect(() => engine.evaluate('*2'), throwsA(isA<SyntaxException>()));
      expect(() => engine.evaluate('1.2.3'), throwsA(isA<SyntaxException>()));
    });

    test('unbalanced parentheses', () {
      expect(
        () => engine.evaluate('(1+2'),
        throwsA(isA<MismatchedParenthesisException>()),
      );
      expect(() => engine.evaluate('1+2)'), throwsA(isA<SyntaxException>()));
    });

    test('invalid characters', () {
      expect(
        () => engine.evaluate('1@2'),
        throwsA(isA<InvalidCharacterException>()),
      );
      expect(
        () => engine.evaluate('.'),
        throwsA(isA<InvalidCharacterException>()),
      );
    });

    test('adjacent numbers are rejected rather than guessed', () {
      expect(() => engine.evaluate('2 3'), throwsA(isA<SyntaxException>()));
      expect(engine.evaluate('2(3)'), Decimal.fromInt(6));
    });

    test('all failures are CalculationException', () {
      for (final expression in ['', '1/0', '1+', '(1', '1@2']) {
        expect(
          () => engine.evaluate(expression),
          throwsA(isA<CalculationException>()),
          reason: expression,
        );
      }
    });
  });

  group('ExpressionTokenizer', () {
    const tokenizer = ExpressionTokenizer();

    test('maps display operators to canonical tokens', () {
      final tokens = tokenizer.tokenize('1×2÷3');
      expect(tokens.map((token) => token.type).toList(), [
        TokenType.number,
        TokenType.multiply,
        TokenType.number,
        TokenType.divide,
        TokenType.number,
        TokenType.end,
      ]);
    });

    test('records positions for error reporting', () {
      final tokens = tokenizer.tokenize('12 + 3');
      expect(tokens.first.position, 0);
      expect(tokens.last.position, 6);
      final invalid = tokenizer.tokenize('1/0').last;
      expect(invalid.type, TokenType.end);
    });
  });

  group('NumberFormatter', () {
    test('removes trailing zeros', () {
      expect(NumberFormatter.format(Decimal.parse('1.5000')), '1.5');
      expect(NumberFormatter.format(Decimal.parse('100.0000000000')), '100');
    });

    test('normalises negative zero', () {
      expect(NumberFormatter.format(Decimal.parse('-0.0000000000')), '0');
    });

    test('respects the fraction digit limit', () {
      expect(
        NumberFormatter.format(
          Decimal.parse('1.23456789012'),
          maxFractionDigits: 3,
        ),
        '1.235',
      );
    });

    test('uses scientific notation for large magnitudes', () {
      expect(
        NumberFormatter.format(Decimal.parse('1000000000000000')),
        '1e+15',
      );
      expect(
        NumberFormatter.format(Decimal.parse('999999999999999')),
        '999999999999999',
      );
      expect(
        NumberFormatter.format(Decimal.parse('-123456789012345678')),
        '-1.2345678901235e+17',
      );
      final factorial = const CalculatorEngine().evaluate('1000!');
      expect(NumberFormatter.format(factorial), '4.0238726007709e+2567');
    });

    test('uses scientific notation for values below the precision', () {
      expect(
        NumberFormatter.format(
          Decimal.parse('0.000000000000094'),
          maxFractionDigits: 10,
        ),
        '9.4e-14',
      );
      expect(
        NumberFormatter.format(
          Decimal.parse('0.000000000000094'),
          maxFractionDigits: 15,
        ),
        '0.000000000000094',
      );
    });

    test('formats integers and zero plainly', () {
      expect(NumberFormatter.format(Decimal.zero), '0');
      expect(NumberFormatter.format(Decimal.fromInt(-42)), '-42');
    });
  });
}
