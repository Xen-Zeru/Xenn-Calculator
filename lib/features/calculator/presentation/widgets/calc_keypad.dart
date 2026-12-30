import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_key.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_button.dart';

const List<List<CalcKey>> kScientificKeypad = [
  [
    CalcKey(
      type: CalcKeyType.function,
      label: 'sin',
      value: 'sin(',
      semanticLabel: 'sine',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: 'cos',
      value: 'cos(',
      semanticLabel: 'cosine',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: 'tan',
      value: 'tan(',
      semanticLabel: 'tangent',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: 'ln',
      value: 'ln(',
      semanticLabel: 'natural logarithm',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: 'log',
      value: 'log(',
      semanticLabel: 'logarithm base 10',
    ),
  ],
  [
    CalcKey(
      type: CalcKeyType.function,
      label: 'sin⁻¹',
      value: 'asin(',
      semanticLabel: 'inverse sine',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: 'cos⁻¹',
      value: 'acos(',
      semanticLabel: 'inverse cosine',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: 'tan⁻¹',
      value: 'atan(',
      semanticLabel: 'inverse tangent',
    ),
    CalcKey(
      type: CalcKeyType.function,
      label: '√',
      value: 'sqrt(',
      semanticLabel: 'square root',
    ),
    CalcKey(
      type: CalcKeyType.power,
      label: 'xʸ',
      value: '^',
      semanticLabel: 'power',
    ),
  ],
  [
    CalcKey(
      type: CalcKeyType.constant,
      label: 'π',
      value: 'π',
      semanticLabel: 'pi',
    ),
    CalcKey(
      type: CalcKeyType.constant,
      label: 'e',
      value: 'e',
      semanticLabel: "Euler's number",
    ),
    CalcKey(
      type: CalcKeyType.postfix,
      label: 'x!',
      value: '!',
      semanticLabel: 'factorial',
    ),
    CalcKey(
      type: CalcKeyType.postfix,
      label: 'x²',
      value: '^2',
      semanticLabel: 'square',
    ),
    CalcKey(
      type: CalcKeyType.postfix,
      label: '1/x',
      value: '^(-1)',
      semanticLabel: 'reciprocal',
    ),
  ],
];

const List<List<CalcKey>> kStandardKeypad = [
  [
    CalcKey(type: CalcKeyType.clear, label: 'C', semanticLabel: 'clear'),
    CalcKey(
      type: CalcKeyType.backspace,
      label: '⌫',
      semanticLabel: 'backspace',
    ),
    CalcKey(
      type: CalcKeyType.leftParen,
      label: '(',
      semanticLabel: 'open parenthesis',
    ),
    CalcKey(
      type: CalcKeyType.rightParen,
      label: ')',
      semanticLabel: 'close parenthesis',
    ),
  ],
  [
    CalcKey(type: CalcKeyType.digit, label: '7', value: '7'),
    CalcKey(type: CalcKeyType.digit, label: '8', value: '8'),
    CalcKey(type: CalcKeyType.digit, label: '9', value: '9'),
    CalcKey(
      type: CalcKeyType.operator,
      label: '÷',
      value: '÷',
      semanticLabel: 'divide',
    ),
  ],
  [
    CalcKey(type: CalcKeyType.digit, label: '4', value: '4'),
    CalcKey(type: CalcKeyType.digit, label: '5', value: '5'),
    CalcKey(type: CalcKeyType.digit, label: '6', value: '6'),
    CalcKey(
      type: CalcKeyType.operator,
      label: '×',
      value: '×',
      semanticLabel: 'multiply',
    ),
  ],
  [
    CalcKey(type: CalcKeyType.digit, label: '1', value: '1'),
    CalcKey(type: CalcKeyType.digit, label: '2', value: '2'),
    CalcKey(type: CalcKeyType.digit, label: '3', value: '3'),
    CalcKey(
      type: CalcKeyType.operator,
      label: '−',
      value: '−',
      semanticLabel: 'minus',
    ),
  ],
  [
    CalcKey(type: CalcKeyType.percent, label: '%', semanticLabel: 'percent'),
    CalcKey(type: CalcKeyType.digit, label: '0', value: '0'),
    CalcKey(
      type: CalcKeyType.decimal,
      label: '.',
      semanticLabel: 'decimal point',
    ),
    CalcKey(
      type: CalcKeyType.operator,
      label: '+',
      value: '+',
      semanticLabel: 'plus',
    ),
  ],
];

const CalcKey kEqualsKey = CalcKey(
  type: CalcKeyType.equals,
  label: '=',
  semanticLabel: 'equals',
);

/// Number of rows the keypad occupies.
int keypadRowCount({required bool showScientific}) =>
    kStandardKeypad.length +
    1 +
    (showScientific ? kScientificKeypad.length : 0);

class CalcKeypad extends StatelessWidget {
  const CalcKeypad({
    super.key,
    required this.onKeyPressed,
    this.showScientific = false,
  });

  final void Function(CalcKey key) onKeyPressed;
  final bool showScientific;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showScientific)
          for (final row in kScientificKeypad) _buildRow(row),
        for (final row in kStandardKeypad) _buildRow(row),
        _buildRow(const [kEqualsKey]),
      ],
    );
  }

  Widget _buildRow(List<CalcKey> row) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final key in row)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs / 2),
                child: CalcButton(
                  keyDef: key,
                  onPressed: () => onKeyPressed(key),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
