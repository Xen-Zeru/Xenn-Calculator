import 'package:decimal/decimal.dart';

class NumberFormatter {
  const NumberFormatter._();

  /// Values at or above this magnitude are shown in scientific notation.
  static final Decimal scientificThreshold = Decimal.ten.pow(15).toDecimal();

  /// Significant digits shown in scientific notation.
  static const int scientificSignificantDigits = 14;

  /// Formats [value] for display.
  ///
  /// Uses plain notation with trailing zeros removed, limited to
  /// [maxFractionDigits]. Values with magnitude ≥ 1e15, or non-zero values too
  /// small to appear within [maxFractionDigits], use scientific notation such
  /// as `4.0238726007709e+2567`.
  static String format(Decimal value, {int maxFractionDigits = 10}) {
    if (value == Decimal.zero) return '0';
    final magnitude = value.abs();
    final smallest = Decimal.ten.pow(-maxFractionDigits).toDecimal();
    if (magnitude >= scientificThreshold || magnitude < smallest) {
      return _scientific(value);
    }
    final text = _trimFraction(value.toStringAsFixed(maxFractionDigits));
    return text == '-0' ? '0' : text;
  }

  /// Builds scientific notation from the plain digit string. Avoids
  /// `Decimal.toStringAsExponential`, which is quadratic in the number of
  /// digits and stalls on values such as `1000!`.
  static String _scientific(Decimal value) {
    const significant = scientificSignificantDigits;
    final text = value.abs().toString();
    final point = text.indexOf('.');
    final integerPart = point < 0 ? text : text.substring(0, point);
    final fractionPart = point < 0 ? '' : text.substring(point + 1);
    final allDigits = '$integerPart$fractionPart';
    final digits = allDigits.replaceFirst(RegExp('^0+'), '');
    var exponent = integerPart.length - 1 - (allDigits.length - digits.length);

    var mantissa = BigInt.parse(
      digits.padRight(significant, '0').substring(0, significant),
    );
    if (digits.length > significant && digits.codeUnitAt(significant) >= 0x35) {
      mantissa += BigInt.one; // round half up
    }
    var mantissaDigits = mantissa.toString();
    if (mantissaDigits.length > significant) {
      mantissaDigits = mantissaDigits.substring(0, significant);
      exponent++;
    }
    final fraction = _trimFraction('0.${mantissaDigits.substring(1)}');
    final body = fraction == '0'
        ? mantissaDigits[0]
        : '${mantissaDigits[0]}${fraction.substring(1)}';
    final sign = value < Decimal.zero ? '-' : '';
    return '$sign${body}e${exponent >= 0 ? '+' : ''}$exponent';
  }

  static String _trimFraction(String text) {
    if (!text.contains('.')) return text;
    final trimmed = text.replaceFirst(RegExp(r'0+$'), '');
    return trimmed.endsWith('.')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
