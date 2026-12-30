import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';

class DecimalMath {
  const DecimalMath._();

  static Decimal divide(
    Decimal left,
    Decimal right, {
    int fractionDigits = kDefaultFractionDigits,
  }) {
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

  static double toDouble(Decimal value, {required String operation}) {
    final result = double.tryParse(value.toString());
    if (result == null || result.isNaN || result.isInfinite) {
      throw NumericOverflowException(operation);
    }
    return result;
  }

  /// Converts a double to a `Decimal`, keeping only the
  /// [kDoubleSignificantDigits] digits a double can represent reliably.
  static Decimal fromDouble(double value, {required String operation}) {
    if (value.isNaN || value.isInfinite) {
      throw NumericOverflowException(operation);
    }
    if (value == 0) return Decimal.zero;
    return Decimal.parse(value.toStringAsPrecision(kDoubleSignificantDigits));
  }

  /// Approximate `log10(|value|)`, usable for values outside double range.
  /// Returns negative infinity for zero.
  static double approximateLog10Abs(Decimal value) {
    if (value == Decimal.zero) return double.negativeInfinity;
    final text = value.abs().toString();
    final asDouble = double.tryParse(text);
    if (asDouble != null && asDouble.isFinite && asDouble > 0) {
      return math.log(asDouble) / math.ln10;
    }
    final point = text.indexOf('.');
    final integerPart = point < 0 ? text : text.substring(0, point);
    if (integerPart != '0') {
      return (integerPart.length - 1).toDouble();
    }
    // Value below double range: count leading fractional zeros.
    final fraction = text.substring(point + 1);
    final firstNonZero = fraction.indexOf(RegExp('[1-9]'));
    return -(firstNonZero + 1).toDouble();
  }

  /// Exact integer power with a size guard.
  ///
  /// Throws [NumericOverflowException] when the result would exceed
  /// [kMaximumResultDigits] digits, and returns zero when the result is too
  /// small to affect [fractionDigits]. Intermediate products keep a bounded
  /// number of significant digits so their scale cannot grow without bound.
  static Decimal integerPower(
    Decimal base,
    BigInt exponent, {
    int fractionDigits = kDefaultFractionDigits,
  }) {
    if (exponent == BigInt.zero) return Decimal.one;
    if (base == Decimal.zero) {
      if (exponent.isNegative) throw const DivisionByZeroException();
      return Decimal.zero;
    }
    if (base.abs() == Decimal.one) {
      return base == Decimal.one || exponent.isEven
          ? Decimal.one
          : -Decimal.one;
    }

    if (exponent.bitLength > 62) {
      throw const NumericOverflowException('Power');
    }

    final magnitude = exponent.toDouble() * approximateLog10Abs(base);
    if (magnitude > kMaximumResultDigits) {
      throw const NumericOverflowException('Power');
    }
    if (magnitude < -(fractionDigits + 1)) {
      return Decimal.zero;
    }

    // Keep enough significant digits that the accumulated relative error
    // stays below 10^-(fractionDigits + 10) of the final magnitude.
    final significant = math.max(0, magnitude.ceil()) + fractionDigits + 10;
    Decimal bounded(Decimal value) {
      final order = approximateLog10Abs(value).floor();
      final allowedScale = math.max(0, significant - order - 1);
      return value.scale > allowedScale
          ? value.round(scale: allowedScale)
          : value;
    }

    final negative = exponent.isNegative;
    var remaining = exponent.abs().toInt();
    var result = Decimal.one;
    var factor = base;
    while (remaining > 0) {
      if (remaining.isOdd) result = bounded(result * factor);
      if (remaining > 1) factor = bounded(factor * factor);
      remaining ~/= 2;
    }
    return negative
        ? divide(Decimal.one, result, fractionDigits: fractionDigits)
        : result;
  }
}
