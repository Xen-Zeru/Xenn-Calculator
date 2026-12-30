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

  /// Inserts a function call opener such as `sin(`.
  function,

  /// Inserts a named constant such as `π`.
  constant,

  /// Binary power operator `^`.
  power,

  /// Applies to the preceding operand: `!`, `^2`, `^(-1)`.
  postfix,
}

class CalcKey {
  const CalcKey({
    required this.type,
    required this.label,
    this.value,
    this.semanticLabel,
  });

  final CalcKeyType type;
  final String label;
  final String? value;

  /// Spoken label for screen readers when [label] is a symbol.
  final String? semanticLabel;
}
