import 'package:decimal/decimal.dart';

class NumberFormatter {
  const NumberFormatter._();

  static String format(Decimal value, {int maxFractionDigits = 10}) {
    var text = value.toStringAsFixed(maxFractionDigits);
    if (text.contains('.')) {
      final trimmed = text.replaceFirst(RegExp(r'0+$'), '');
      text = trimmed.endsWith('.')
          ? trimmed.substring(0, trimmed.length - 1)
          : trimmed;
    }
    return text == '-0' ? '0' : text;
  }
}
