import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:xenn_calculator/core/database/database_provider.dart';
import 'package:xenn_calculator/core/utils/number_formatter.dart';
import 'package:xenn_calculator/features/calculator/data/calculation_repository.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_entry.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_exception.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_engine.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_key.dart';
import 'package:xenn_calculator/features/settings/application/settings_providers.dart';

final calculatorEngineProvider = Provider<CalculatorEngine>((ref) {
  final settings = ref.watch(calculatorSettingsProvider);
  return CalculatorEngine(
    angleUnit: settings.angleUnit,
    fractionDigits: settings.fractionDigits,
  );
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

final RegExp _scientificPattern = RegExp(r'[a-zA-Zπτφ√^!]');
final RegExp _trigPattern = RegExp(r'(sin|cos|tan)\(');
final RegExp _trailingFunction = RegExp(r'[a-zA-Z]+\($');

/// Classifies an expression for history: whether it used scientific features
/// and, for trigonometric input, which angle unit it was evaluated in.
({CalculationMode mode, AngleUnit? angleUnit}) classifyExpression(
  String expression,
  AngleUnit angleUnit,
) {
  final scientific = _scientificPattern.hasMatch(expression);
  return (
    mode: scientific ? CalculationMode.scientific : CalculationMode.standard,
    angleUnit: _trigPattern.hasMatch(expression) ? angleUnit : null,
  );
}

class CalculatorController extends Notifier<CalculatorState> {
  @override
  CalculatorState build() => const CalculatorState();

  void pressKey(CalcKey key) {
    switch (key.type) {
      case CalcKeyType.digit:
        _appendOperand(key.value!);
      case CalcKeyType.operator:
        _appendOperator(_canonical(key.value!));
      case CalcKeyType.power:
        _appendOperator('^');
      case CalcKeyType.decimal:
        _appendDecimal();
      case CalcKeyType.leftParen:
        _append('(');
      case CalcKeyType.rightParen:
        _append(')');
      case CalcKeyType.percent:
      case CalcKeyType.postfix:
        _appendPostfix(key.type == CalcKeyType.percent ? '%' : key.value!);
      case CalcKeyType.function:
      case CalcKeyType.constant:
        _append(key.value!);
      case CalcKeyType.backspace:
        _backspace();
      case CalcKeyType.clear:
        state = const CalculatorState();
      case CalcKeyType.equals:
        evaluate();
    }
  }

  Future<void> evaluate() async {
    final expression = state.expression.trim();
    if (expression.isEmpty) {
      state = const CalculatorState(
        errorMessage: 'Enter an expression to calculate.',
      );
      return;
    }

    final settings = ref.read(calculatorSettingsProvider);
    try {
      final value = ref.read(calculatorEngineProvider).evaluate(expression);
      final display = NumberFormatter.format(
        value,
        maxFractionDigits: settings.fractionDigits,
      );
      state = CalculatorState(expression: state.expression, result: display);
      final classification = classifyExpression(expression, settings.angleUnit);
      await ref
          .read(calculationRepositoryProvider)
          .save(
            expression: expression,
            result: display,
            mode: classification.mode,
            angleUnit: classification.angleUnit,
          );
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

  String get _last {
    final expression = state.expression;
    return expression.isEmpty ? '' : expression[expression.length - 1];
  }

  void _append(String text) {
    state = CalculatorState(expression: state.expression + text);
  }

  /// Digits after `)`, a constant or a postfix operator get an explicit `*`,
  /// because adjacent number tokens are not implied multiplication.
  void _appendOperand(String digit) {
    final needsMultiply = ')πe!%'.contains(_last) && _last.isNotEmpty;
    _append(needsMultiply ? '*$digit' : digit);
  }

  void _appendOperator(String operator) {
    final expression = state.expression;
    if (expression.isEmpty || _last == '(') {
      if (operator == '-') _append(operator);
      return;
    }
    if ('+-*/^'.contains(_last)) {
      // A lone leading minus cannot be swapped for a binary operator.
      if (expression.length == 1) return;
      state = CalculatorState(
        expression:
            '${expression.substring(0, expression.length - 1)}$operator',
      );
      return;
    }
    _append(operator);
  }

  /// Postfix operators need a completed operand before them.
  void _appendPostfix(String text) {
    if (_last.isEmpty || '+-*/^('.contains(_last)) return;
    _append(text);
  }

  void _appendDecimal() {
    final expression = state.expression;
    if (_trailingNumber(expression).contains('.')) return;
    if (_trailingNumber(expression).isEmpty) {
      final prefix = ')πe!%'.contains(_last) && _last.isNotEmpty ? '*' : '';
      state = CalculatorState(expression: '$expression${prefix}0.');
      return;
    }
    _append('.');
  }

  /// Removes one character, or a whole function opener such as `sin(`.
  void _backspace() {
    final expression = state.expression;
    if (expression.isEmpty) return;
    final match = _trailingFunction.firstMatch(expression);
    final cut = match != null ? match.start : expression.length - 1;
    state = CalculatorState(expression: expression.substring(0, cut));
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
