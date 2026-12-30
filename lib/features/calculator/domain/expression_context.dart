import 'package:decimal/decimal.dart';

abstract interface class ExpressionContext {
  Decimal constant(String name);

  Decimal call(String name, List<Decimal> arguments);
}
