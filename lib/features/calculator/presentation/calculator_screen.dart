import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/features/calculator/application/calculator_providers.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_display.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_keypad.dart';
import 'package:xenn_calculator/features/history/presentation/widgets/calculation_history_list.dart';
import 'package:xenn_calculator/features/settings/application/settings_providers.dart';

/// Height reserved for the display card above the keypad.
const double _displayHeight = 148;

/// Smallest comfortable key row; below this the panel starts collapsed and
/// the keypad scrolls instead of shrinking.
const double _minimumRowHeight = 48;

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  /// Null until the user toggles the panel; until then it follows the space.
  bool? _scientificOverride;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(calculatorControllerProvider);
    final settings = ref.watch(calculatorSettingsProvider);
    final controller = ref.read(calculatorControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final keypadSpace =
              constraints.maxHeight - _displayHeight - AppSpacing.sm;
          final fitsScientific =
              keypadSpace >=
              keypadRowCount(showScientific: true) * _minimumRowHeight;
          final showScientific = _scientificOverride ?? fitsScientific;

          final display = CalcDisplay(
            expression: state.expression,
            result: state.result,
            errorMessage: state.errorMessage,
            angleUnit: settings.angleUnit,
            fractionDigits: settings.fractionDigits,
            showScientific: showScientific,
            onToggleAngleUnit: () => ref
                .read(settingsRepositoryProvider)
                .setAngleUnit(
                  settings.angleUnit == AngleUnit.degrees
                      ? AngleUnit.radians
                      : AngleUnit.degrees,
                ),
            onToggleScientific: () =>
                setState(() => _scientificOverride = !showScientific),
          );
          final keypad = CalcKeypad(
            onKeyPressed: controller.pressKey,
            showScientific: showScientific,
          );
          final minimumKeypadHeight =
              keypadRowCount(showScientific: showScientific) *
              _minimumRowHeight;

          Widget calculator = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              display,
              const SizedBox(height: AppSpacing.sm),
              if (keypadSpace >= minimumKeypadHeight)
                Expanded(child: keypad)
              else
                SizedBox(height: minimumKeypadHeight, child: keypad),
            ],
          );
          if (keypadSpace < minimumKeypadHeight) {
            calculator = SingleChildScrollView(child: calculator);
          }

          if (!wide) return calculator;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: calculator),
              const SizedBox(width: AppSpacing.lg),
              const Expanded(flex: 2, child: CalculationHistoryList()),
            ],
          );
        },
      ),
    );
  }
}
