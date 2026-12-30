import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';
import 'package:xenn_calculator/features/calculator/domain/decimal_math.dart';
import 'package:xenn_calculator/features/calculator/domain/expression_context.dart';

double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;

double _cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;

double _tanh(double x) {
  if (x > 20) return 1.0;
  if (x < -20) return -1.0;
  return _sinh(x) / _cosh(x);
}

double _log10(double x) => math.log(x) / math.ln10;

class ScientificContext implements ExpressionContext {
  const ScientificContext({
    this.angleUnit = AngleUnit.degrees,
    this.fractionDigits = kDefaultFractionDigits,
  });

  final AngleUnit angleUnit;
  final int fractionDigits;

  static final Decimal pi = Decimal.parse(
    '3.14159265358979323846264338327950288419716939937510',
  );
  static final Decimal e = Decimal.parse(
    '2.71828182845904523536028747135266249775724709369995',
  );
  static final Decimal tau = Decimal.parse(
    '6.28318530717958647692528676655900576839433879875021',
  );
  static final Decimal phi = Decimal.parse(
    '1.61803398874989484820458683436563811772030917980576',
  );

  @override
  Decimal constant(String name) {
    return switch (name.toLowerCase()) {
      'pi' || 'π' => pi,
      'e' => e,
      'tau' || 'τ' => tau,
      'phi' || 'φ' => phi,
      _ => throw UnknownIdentifierException(name),
    };
  }

  @override
  Decimal call(String name, List<Decimal> arguments) {
    final function = name.toLowerCase();
    switch (function) {
      case 'sin':
        return _trigForward(function, arguments);
      case 'cos':
        return _trigForward(function, arguments);
      case 'tan':
        return _trigForward(function, arguments);
      case 'asin':
      case 'arcsin':
        return _trigInverse(function, arguments, math.asin);
      case 'acos':
      case 'arccos':
        return _trigInverse(function, arguments, math.acos);
      case 'atan':
      case 'arctan':
        return _trigInverse(function, arguments, math.atan);
      case 'sinh':
        return _unary(function, arguments, _sinh);
      case 'cosh':
        return _unary(function, arguments, _cosh);
      case 'tanh':
        return _unary(function, arguments, _tanh);
      case 'ln':
        return _positiveLog(function, arguments, math.log);
      case 'log10':
        return _positiveLog(function, arguments, _log10);
      case 'log':
        return _logWithOptionalBase(function, arguments);
      case 'exp':
        return _unary(function, arguments, math.exp);
      case 'sqrt':
        return _sqrt(arguments);
      case 'cbrt':
        return _rootWithDegree(arguments, 3, 'cbrt');
      case 'root':
        return _root(arguments);
      case 'pow':
        return _power(arguments);
      case 'abs':
        return _singleDecimal(function, arguments, (value) => value.abs());
      case 'floor':
        return _singleDecimal(function, arguments, (value) => value.floor());
      case 'ceil':
        return _singleDecimal(function, arguments, (value) => value.ceil());
      case 'round':
        return _singleDecimal(function, arguments, (value) => value.round());
      case 'fact':
      case 'factorial':
        return _factorial(function, arguments);
      default:
        throw UnknownIdentifierException(name);
    }
  }

  /// Results of sin/cos smaller than this are rounding noise from argument
  /// reduction (for example `sin(π)` ≈ 1.2e-16) and are treated as zero.
  static const double _trigNoiseFloor = 1e-15;

  Decimal _trigForward(String name, List<Decimal> arguments) {
    _expectArgumentCount(name, arguments, 1);
    var argument = arguments.first;
    if (angleUnit == AngleUnit.degrees) {
      // Reduce exactly in Decimal so large angles keep full accuracy.
      argument = argument % Decimal.fromInt(360);
    }
    final radians = _toRadians(DecimalMath.toDouble(argument, operation: name));
    final sine = _snap(math.sin(radians));
    final cosine = _snap(math.cos(radians));
    final double result;
    switch (name) {
      case 'sin':
        result = sine;
      case 'cos':
        result = cosine;
      default:
        if (cosine == 0) {
          throw InvalidDomainException(name, 'undefined where cosine is zero');
        }
        result = sine / cosine;
    }
    return _fromDimensionless(result, name);
  }

  double _snap(double value) => value.abs() < _trigNoiseFloor ? 0 : value;

  Decimal _trigInverse(
    String name,
    List<Decimal> arguments,
    double Function(double) operation,
  ) {
    _expectArgumentCount(name, arguments, 1);
    final input = DecimalMath.toDouble(arguments.first, operation: name);
    if (input < -1 || input > 1) {
      throw InvalidDomainException(name, 'input must be between -1 and 1');
    }
    final radians = operation(input);
    final output = angleUnit == AngleUnit.radians
        ? radians
        : radians * 180.0 / math.pi;
    return _fromDimensionless(output, name);
  }

  Decimal _unary(
    String name,
    List<Decimal> arguments,
    double Function(double) operation,
  ) {
    _expectArgumentCount(name, arguments, 1);
    final input = DecimalMath.toDouble(arguments.first, operation: name);
    return _fromDimensionless(operation(input), name);
  }

  Decimal _positiveLog(
    String name,
    List<Decimal> arguments,
    double Function(double) operation,
  ) {
    _expectArgumentCount(name, arguments, 1);
    final input = DecimalMath.toDouble(arguments.first, operation: name);
    if (input <= 0) {
      throw InvalidDomainException(name, 'input must be positive');
    }
    return _fromDimensionless(operation(input), name);
  }

  Decimal _logWithOptionalBase(String name, List<Decimal> arguments) {
    if (arguments.length == 1) {
      return _positiveLog('log10', arguments, _log10);
    }
    _expectArgumentCount(name, arguments, 2);
    final base = DecimalMath.toDouble(arguments.first, operation: name);
    final value = DecimalMath.toDouble(arguments.last, operation: name);
    if (base <= 0 || base == 1) {
      throw InvalidDomainException(name, 'base must be positive and not 1');
    }
    if (value <= 0) {
      throw InvalidDomainException(name, 'value must be positive');
    }
    return _fromDimensionless(math.log(value) / math.log(base), name);
  }

  Decimal _sqrt(List<Decimal> arguments) {
    _expectArgumentCount('sqrt', arguments, 1);
    final input = DecimalMath.toDouble(arguments.first, operation: 'sqrt');
    if (input < 0) {
      throw const InvalidDomainException(
        'sqrt',
        'square root of a negative number is undefined',
      );
    }
    return _fromDimensionless(math.sqrt(input), 'sqrt');
  }

  Decimal _root(List<Decimal> arguments) {
    _expectArgumentCount('root', arguments, 2);
    final degreeValue = arguments.first;
    if (!degreeValue.isInteger) {
      throw const InvalidDomainException(
        'root',
        'root degree must be an integer',
      );
    }
    final degree = degreeValue.toBigInt().toInt();
    if (degree == 0) {
      throw const DivisionByZeroException();
    }
    return _rootWithDegree([arguments.last], degree, 'root');
  }

  Decimal _rootWithDegree(List<Decimal> arguments, int degree, String name) {
    _expectArgumentCount(name, arguments, 1);
    final radicand = DecimalMath.toDouble(arguments.first, operation: name);
    if (radicand < 0 && degree.isEven) {
      throw InvalidDomainException(
        name,
        'even root of a negative number is undefined',
      );
    }
    final magnitude = math.pow(radicand.abs(), 1 / degree).toDouble();
    final result = radicand < 0 ? -magnitude : magnitude;
    return _fromDimensionless(result, name);
  }

  Decimal _power(List<Decimal> arguments) {
    _expectArgumentCount('pow', arguments, 2);
    final base = arguments.first;
    final exponent = arguments.last;

    // 0^0 is defined as 1, matching IEEE-754 pow, Dart, Python and NumPy.
    if (exponent.isInteger) {
      return DecimalMath.integerPower(
        base,
        exponent.toBigInt(),
        fractionDigits: fractionDigits,
      );
    }
    if (base == Decimal.zero) {
      if (exponent < Decimal.zero) throw const DivisionByZeroException();
      return Decimal.zero;
    }
    if (base < Decimal.zero) {
      throw const InvalidDomainException(
        'pow',
        'a negative base with a fractional exponent is undefined',
      );
    }
    final result = math
        .pow(
          DecimalMath.toDouble(base, operation: 'pow'),
          DecimalMath.toDouble(exponent, operation: 'pow'),
        )
        .toDouble();
    return _fromDimensionless(result, 'pow');
  }

  Decimal _singleDecimal(
    String name,
    List<Decimal> arguments,
    Decimal Function(Decimal) operation,
  ) {
    _expectArgumentCount(name, arguments, 1);
    return operation(arguments.first);
  }

  Decimal _factorial(String name, List<Decimal> arguments) {
    _expectArgumentCount(name, arguments, 1);
    final input = arguments.first;
    if (!input.isInteger || input < Decimal.zero) {
      throw InvalidDomainException(
        name,
        'factorial is defined for non-negative integers only',
      );
    }
    if (input > Decimal.fromInt(1000)) {
      throw NumericOverflowException(name);
    }
    final limit = input.toBigInt().toInt();
    var result = BigInt.one;
    for (var value = 2; value <= limit; value++) {
      result *= BigInt.from(value);
    }
    return Decimal.fromBigInt(result);
  }

  void _expectArgumentCount(String name, List<Decimal> arguments, int count) {
    if (arguments.length != count) {
      throw InvalidArgumentCountException(name, count, arguments.length);
    }
  }

  double _toRadians(double value) {
    return angleUnit == AngleUnit.radians ? value : value * math.pi / 180.0;
  }

  Decimal _fromDimensionless(double value, String name) {
    return DecimalMath.fromDouble(value, operation: name);
  }
}
