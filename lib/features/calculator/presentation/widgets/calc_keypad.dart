import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_key.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_button.dart';

const List<List<CalcKey>> kStandardKeypad = [
  [
    CalcKey(type: CalcKeyType.clear, label: 'C'),
    CalcKey(type: CalcKeyType.backspace, label: '⌫'),
    CalcKey(type: CalcKeyType.leftParen, label: '('),
    CalcKey(type: CalcKeyType.rightParen, label: ')'),
  ],
  [
    CalcKey(type: CalcKeyType.digit, label: '7', value: '7'),
    CalcKey(type: CalcKeyType.digit, label: '8', value: '8'),
    CalcKey(type: CalcKeyType.digit, label: '9', value: '9'),
    CalcKey(type: CalcKeyType.operator, label: '÷', value: '÷'),
  ],
  [
    CalcKey(type: CalcKeyType.digit, label: '4', value: '4'),
    CalcKey(type: CalcKeyType.digit, label: '5', value: '5'),
    CalcKey(type: CalcKeyType.digit, label: '6', value: '6'),
    CalcKey(type: CalcKeyType.operator, label: '×', value: '×'),
  ],
  [
    CalcKey(type: CalcKeyType.digit, label: '1', value: '1'),
    CalcKey(type: CalcKeyType.digit, label: '2', value: '2'),
    CalcKey(type: CalcKeyType.digit, label: '3', value: '3'),
    CalcKey(type: CalcKeyType.operator, label: '−', value: '−'),
  ],
  [
    CalcKey(type: CalcKeyType.percent, label: '%'),
    CalcKey(type: CalcKeyType.digit, label: '0', value: '0'),
    CalcKey(type: CalcKeyType.decimal, label: '.'),
    CalcKey(type: CalcKeyType.operator, label: '+', value: '+'),
  ],
];

const CalcKey kEqualsKey = CalcKey(type: CalcKeyType.equals, label: '=');

class CalcKeypad extends StatelessWidget {
  const CalcKeypad({super.key, required this.onKeyPressed});

  final void Function(CalcKey key) onKeyPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in kStandardKeypad)
          Expanded(
            child: Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: CalcButton(
                        keyDef: key,
                        onPressed: () => onKeyPressed(key),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: SizedBox(
              width: double.infinity,
              child: CalcButton(
                keyDef: kEqualsKey,
                onPressed: () => onKeyPressed(kEqualsKey),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
