enum CalcKeyType {
  digit,
  operator,
  clear,
  backspace,
  decimal,
  leftParen,
  rightParen,
  percent,
  equals,
}

class CalcKey {
  const CalcKey({required this.type, required this.label, this.value});

  final CalcKeyType type;
  final String label;
  final String? value;
}
