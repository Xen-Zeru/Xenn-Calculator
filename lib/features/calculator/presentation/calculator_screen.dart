import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/features/calculator/application/calculator_providers.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_display.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_keypad.dart';
import 'package:xenn_calculator/features/history/presentation/widgets/calculation_history_list.dart';

class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorControllerProvider);
    final controller = ref.read(calculatorControllerProvider.notifier);

    final display = CalcDisplay(
      expression: state.expression,
      result: state.result,
      errorMessage: state.errorMessage,
    );
    final keypad = SizedBox(
      height: 400,
      child: CalcKeypad(onKeyPressed: controller.pressKey),
    );

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 720) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        display,
                        const SizedBox(height: AppSpacing.md),
                        keypad,
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                const Expanded(flex: 2, child: CalculationHistoryList()),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                display,
                const SizedBox(height: AppSpacing.md),
                keypad,
              ],
            ),
          );
        },
      ),
    );
  }
}
