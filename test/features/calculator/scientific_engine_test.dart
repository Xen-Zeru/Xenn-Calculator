import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_engine.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_token.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_tokenizer.dart';

void main() {
  const degreesEngine = CalculatorEngine(angleUnit: AngleUnit.degrees);
  const radiansEngine = CalculatorEngine(angleUnit: AngleUnit.radians);

  void expectValue(
    CalculatorEngine engine,
    String expression,
    String expected,
  ) {
    expect(
      engine.evaluate(expression),
      Decimal.parse(expected),
      reason: expression,
    );
  }

  group('trigonometry in degrees', () {
    test('forward functions', () {
      expectValue(degreesEngine, 'sin(30)', '0.5');
      expectValue(degreesEngine, 'cos(60)', '0.5');
      expectValue(degreesEngine, 'tan(45)', '1');
      expectValue(degreesEngine, 'sin(0)', '0');
      expectValue(degreesEngine, 'cos(0)', '1');
      expectValue(degreesEngine, 'cos(180)', '-1');
    });

    test('inverse functions return degrees', () {
      expectValue(degreesEngine, 'asin(0.5)', '30');
      expectValue(degreesEngine, 'acos(0.5)', '60');
      expectValue(degreesEngine, 'atan(1)', '45');
    });
  });

  group('trigonometry in radians', () {
    test('forward functions', () {
      expectValue(radiansEngine, 'sin(pi/2)', '1');
      expectValue(radiansEngine, 'cos(pi)', '-1');
      expectValue(radiansEngine, 'sin(0)', '0');
    });

    test('inverse functions return radians', () {
      expectValue(radiansEngine, 'asin(0.5)', '0.5235987756');
      expectValue(radiansEngine, 'acos(0.5)', '1.0471975512');
      expectValue(radiansEngine, 'atan(1)', '0.7853981634');
    });
  });

  group('hyperbolic functions', () {
    test('independent reference values', () {
      expectValue(degreesEngine, 'sinh(1)', '1.1752011936');
      expectValue(degreesEngine, 'cosh(1)', '1.5430806348');
      expectValue(degreesEngine, 'tanh(1)', '0.761594156');
      expectValue(degreesEngine, 'sinh(0)', '0');
      expectValue(degreesEngine, 'cosh(0)', '1');
    });
  });

  group('logarithms and exponentials', () {
    test('independent reference values', () {
      expectValue(degreesEngine, 'ln(e)', '1');
      expectValue(degreesEngine, 'ln(2)', '0.6931471806');
      expectValue(degreesEngine, 'log10(1000)', '3');
      expectValue(degreesEngine, 'log(100)', '2');
      expectValue(degreesEngine, 'log(2,8)', '3');
      expectValue(degreesEngine, 'log(10,100)', '2');
      expectValue(degreesEngine, 'exp(1)', '2.7182818285');
      expectValue(degreesEngine, 'exp(2)', '7.3890560989');
    });
  });

  group('powers and roots', () {
    test('square and cube roots', () {
      expectValue(degreesEngine, 'sqrt(2)', '1.4142135624');
      expectValue(degreesEngine, 'sqrt(9)', '3');
      expectValue(degreesEngine, 'cbrt(27)', '3');
      expectValue(degreesEngine, 'root(4,16)', '2');
      expectValue(degreesEngine, 'root(3,-8)', '-2');
    });

    test('integer powers are exact and right associative', () {
      expectValue(degreesEngine, '2^10', '1024');
      expectValue(degreesEngine, '2^-3', '0.125');
      expectValue(degreesEngine, '0^0', '1');
      expectValue(degreesEngine, '2^3^2', '512');
      expectValue(degreesEngine, '(-2)^3', '-8');
    });

    test('fractional powers use reference values', () {
      expectValue(degreesEngine, '2^0.5', '1.4142135624');
      expectValue(degreesEngine, 'pow(4,0.5)', '2');
    });
  });

  group('constants', () {
    test('named and unicode constants', () {
      expectValue(degreesEngine, 'pi', '3.1415926536');
      expectValue(degreesEngine, 'e', '2.7182818285');
      expectValue(degreesEngine, 'tau', '6.2831853072');
      expectValue(degreesEngine, 'phi', '1.6180339887');
      expectValue(degreesEngine, 'π', '3.1415926536');
      expectValue(degreesEngine, '2π', '6.2831853072');
    });
  });

  group('numeric helpers', () {
    test('rounding, absolute value and factorial', () {
      expectValue(degreesEngine, 'abs(-3.5)', '3.5');
      expectValue(degreesEngine, 'floor(2.9)', '2');
      expectValue(degreesEngine, 'ceil(2.1)', '3');
      expectValue(degreesEngine, 'round(2.5)', '3');
      expectValue(degreesEngine, '5!', '120');
      expectValue(degreesEngine, '10!', '3628800');
    });
  });

  group('composition with arithmetic', () {
    test('functions compose with the phase 1 grammar', () {
      expectValue(degreesEngine, '2*sin(30)', '1');
      expectValue(degreesEngine, 'sqrt(9)+1', '4');
      expectValue(degreesEngine, 'ln(e^2)', '2');
      expectValue(degreesEngine, '(1+1)!+sqrt(4)', '4');
      expectValue(degreesEngine, '50%+sin(30)', '1');
    });
  });

  group('implied multiplication', () {
    test('operand followed by function, constant or parenthesis', () {
      expectValue(degreesEngine, '2(3+1)', '8');
      expectValue(degreesEngine, '3sin(30)', '1.5');
      expectValue(degreesEngine, '(2)(3)', '6');
      expectValue(degreesEngine, '(1+2)π', '9.4247779608');
      expectValue(degreesEngine, '-2(3)', '-6');
      expectValue(degreesEngine, '2^3(2)', '16');
      expectValue(degreesEngine, '6/2(3)', '9');
    });

    test('adjacent numbers stay a syntax error', () {
      expect(
        () => degreesEngine.evaluate('2 3'),
        throwsA(isA<SyntaxException>()),
      );
    });
  });

  group('trigonometric noise and large angles', () {
    test('exact zeros and periodicity', () {
      expectValue(degreesEngine, 'sin(180)', '0');
      expectValue(degreesEngine, 'cos(90)', '0');
      expectValue(degreesEngine, 'tan(180)', '0');
      expectValue(degreesEngine, 'sin(36000030)', '0.5');
      expectValue(degreesEngine, 'sin(-30)', '-0.5');
      expectValue(radiansEngine, 'sin(pi)', '0');
      expect(
        () => degreesEngine.evaluate('1/sin(180)'),
        throwsA(isA<DivisionByZeroException>()),
      );
      expect(
        () => radiansEngine.evaluate('tan(pi/2)'),
        throwsA(isA<InvalidDomainException>()),
      );
    });
  });

  group('powers with large and small magnitudes', () {
    test('match independent reference values', () {
      expectValue(degreesEngine, '0.5^-40', '1099511627776');
      expectValue(degreesEngine, '1.1^100', '13780.6123398223');
      expectValue(degreesEngine, '0.9^100', '0.0000265614');
      expectValue(degreesEngine, '1^1000000000000000000000', '1');
      expectValue(degreesEngine, '(-1)^1000000000000000000001', '-1');
      expectValue(degreesEngine, '0.1^50', '0');
      expectValue(degreesEngine, '0^5', '0');
      expectValue(degreesEngine, '0^0.5', '0');
    });
  });

  group('precision control', () {
    test('lower precision rounds all derived values', () {
      final engine = const CalculatorEngine(fractionDigits: 4);
      expectValue(engine, '1/3', '0.3333');
      expectValue(engine, 'sqrt(2)', '1.4142');
      expectValue(engine, 'sin(30)', '0.5');
    });

    test('higher precision keeps more digits', () {
      final engine = const CalculatorEngine(fractionDigits: 12);
      expectValue(engine, '1/7', '0.142857142857');
    });

    test('constants round to the selected precision', () {
      expectValue(const CalculatorEngine(fractionDigits: 4), 'pi', '3.1416');
      expectValue(
        const CalculatorEngine(fractionDigits: 15),
        'e',
        '2.718281828459045',
      );
    });

    test('tiny results survive at 15 digits', () {
      final engine = const CalculatorEngine(fractionDigits: 15);
      expectValue(engine, 'exp(-30)', '0.000000000000094');
    });
  });

  group('scientific domain errors', () {
    test('undefined real results', () {
      expect(
        () => degreesEngine.evaluate('sqrt(-1)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('ln(0)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('log10(-5)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('asin(2)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('acos(-1.5)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('tan(90)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('log(1,10)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('root(2,-4)'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('(-2)^0.5'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(
        () => degreesEngine.evaluate('3.5!'),
        throwsA(isA<InvalidDomainException>()),
      );
      expect(() => degreesEngine.evaluate('sqrt(0)'), returnsNormally);
    });

    test('zero and overflow constraints', () {
      expect(
        () => degreesEngine.evaluate('0^-1'),
        throwsA(isA<DivisionByZeroException>()),
      );
      expect(
        () => degreesEngine.evaluate('root(0,8)'),
        throwsA(isA<DivisionByZeroException>()),
      );
      expect(
        () => degreesEngine.evaluate('1001!'),
        throwsA(isA<NumericOverflowException>()),
      );
    });

    test('huge powers fail fast instead of freezing', () {
      final stopwatch = Stopwatch()..start();
      for (final expression in ['9^9^9', '1000!^1000', '10^100000']) {
        expect(
          () => degreesEngine.evaluate(expression),
          throwsA(isA<NumericOverflowException>()),
          reason: expression,
        );
      }
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('function and constant validation', () {
      expect(
        () => degreesEngine.evaluate('sin()'),
        throwsA(isA<InvalidArgumentCountException>()),
      );
      expect(
        () => degreesEngine.evaluate('sin(1,2)'),
        throwsA(isA<InvalidArgumentCountException>()),
      );
      expect(
        () => degreesEngine.evaluate('log()'),
        throwsA(isA<InvalidArgumentCountException>()),
      );
      expect(
        () => degreesEngine.evaluate('foo(1)'),
        throwsA(isA<UnknownIdentifierException>()),
      );
      expect(
        () => degreesEngine.evaluate('xyz'),
        throwsA(isA<UnknownIdentifierException>()),
      );
    });

    test('all scientific failures are CalculationException', () {
      for (final expression in [
        'sqrt(-1)',
        'ln(0)',
        'asin(2)',
        'tan(90)',
        '0^-1',
        'foo(1)',
        'sin()',
      ]) {
        expect(
          () => degreesEngine.evaluate(expression),
          throwsA(isA<CalculationException>()),
          reason: expression,
        );
      }
    });
  });

  group('scientific tokenizer', () {
    test('recognises functions, constants and symbols', () {
      final tokens = const ExpressionTokenizer().tokenize('sin(π)+2^3!');
      expect(tokens.map((token) => token.type).toList(), [
        TokenType.identifier,
        TokenType.leftParen,
        TokenType.identifier,
        TokenType.rightParen,
        TokenType.plus,
        TokenType.number,
        TokenType.power,
        TokenType.number,
        TokenType.factorial,
        TokenType.end,
      ]);
      expect(tokens.first.text, 'sin');
      expect(tokens[2].text, 'pi');
    });

    test('maps unicode root symbol', () {
      final tokens = const ExpressionTokenizer().tokenize('√9');
      expect(tokens.first.text, 'sqrt');
      expect(const CalculatorEngine().evaluate('√9'), Decimal.parse('3'));
    });
  });
}
