enum CalculationMode { standard, scientific, statistics }

class CalculationEntry {
  const CalculationEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.mode,
    required this.isFavorite,
    required this.hasError,
    required this.createdAt,
  });

  final String id;
  final String expression;
  final String result;
  final CalculationMode mode;
  final bool isFavorite;
  final bool hasError;
  final DateTime createdAt;
}
