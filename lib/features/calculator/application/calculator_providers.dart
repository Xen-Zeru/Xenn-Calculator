import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:xenn_calculator/core/database/database_provider.dart';
import 'package:xenn_calculator/core/utils/number_formatter.dart';
import 'package:xenn_calculator/features/calculator/data/calculation_repository.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_entry.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_engine.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_key.dart';

final calculatorEngineProvider = Provider<CalculatorEngine>((ref) {
  return const CalculatorEngine();
});

final calculationRepositoryProvider = Provider<CalculationRepository>((ref) {
  return CalculationRepository(ref.watch(databaseProvider), const Uuid());
});

final recentCalculationsProvider = StreamProvider<List<CalculationEntry>>((
  ref,
) {
  return ref.watch(calculationRepositoryProvider).watchRecent();
});

class CalculatorState {
  const CalculatorState({
    this.expression = '',
    this.result = '',
    this.errorMessage,
  });

  final String expression;
  final String result;
  final String? errorMessage;
}

class CalculatorController extends Notifier<CalculatorState> {
  @override
  CalculatorState build() => const CalculatorState();

  void pressKey(CalcKey key) {
    switch (key.type) {
      case CalcKeyType.digit:
        _append(key.value!);
        break;
      case CalcKeyType.operator:
        _appendOperator(_canonical(key.value!));
        break;
      case CalcKeyType.decimal:
        _appendDecimal();
        break;
      case CalcKeyType.leftParen:
        _append('(');
        break;
      case CalcKeyType.rightParen:
        _append(')');
        break;
      case CalcKeyType.percent:
        _append('%');
        break;
      case CalcKeyType.backspace:
        _backspace();
        break;
      case CalcKeyType.clear:
        state = const CalculatorState();
        break;
      case CalcKeyType.equals:
        evaluate();
        break;
    }
  }

  Future<void> evaluate() async {
    final expression = state.expression.trim();
    if (expression.isEmpty) {
      state = CalculatorState(
        errorMessage: 'Enter an expression to calculate.',
      );
      return;
    }

    try {
      final value = ref.read(calculatorEngineProvider).evaluate(expression);
      final display = NumberFormatter.format(value);
      state = CalculatorState(expression: state.expression, result: display);
      await ref
          .read(calculationRepositoryProvider)
          .save(expression: expression, result: display);
    } on CalculationException catch (error) {
      state = CalculatorState(
        expression: state.expression,
        errorMessage: error.message,
      );
    }
  }

  String _canonical(String symbol) {
    return switch (symbol) {
      '÷' => '/',
      '×' => '*',
      '−' => '-',
      _ => symbol,
    };
  }

  void _append(String text) {
    state = CalculatorState(expression: state.expression + text);
  }

  void _appendOperator(String operator) {
    final expression = state.expression;
    if (expression.isEmpty) {
      if (operator == '-') _append(operator);
      return;
    }
    final last = expression.substring(expression.length - 1);
    if ('+-*/%'.contains(last)) {
      state = CalculatorState(
        expression:
            '${expression.substring(0, expression.length - 1)}$operator',
      );
      return;
    }
    _append(operator);
  }

  void _appendDecimal() {
    final expression = state.expression;
    if (_trailingNumber(expression).contains('.')) return;
    if (_trailingNumber(expression).isEmpty) {
      final prefix = expression.isNotEmpty && expression.endsWith(')')
          ? '×'
          : '';
      state = CalculatorState(expression: '$expression${prefix}0.');
      return;
    }
    _append('.');
  }

  void _backspace() {
    final expression = state.expression;
    if (expression.isEmpty) return;
    state = CalculatorState(
      expression: expression.substring(0, expression.length - 1),
    );
  }

  String _trailingNumber(String expression) {
    var start = expression.length;
    while (start > 0) {
      final character = expression[start - 1];
      final isDigit =
          character.codeUnitAt(0) >= 48 && character.codeUnitAt(0) <= 57;
      if (!isDigit && character != '.') break;
      start--;
    }
    return expression.substring(start);
  }
}

final calculatorControllerProvider =
    NotifierProvider<CalculatorController, CalculatorState>(
      CalculatorController.new,
    );
