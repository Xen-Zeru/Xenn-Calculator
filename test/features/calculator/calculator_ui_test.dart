import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/core/theme/app_theme.dart';
import 'package:xenn_calculator/features/calculator/application/calculator_providers.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_entry.dart';
import 'package:xenn_calculator/features/calculator/presentation/expression_display.dart';
import 'package:xenn_calculator/features/settings/data/settings_repository.dart';
import 'package:xenn_calculator/features/calculator/presentation/calculator_screen.dart';
import 'package:xenn_calculator/features/calculator/presentation/widgets/calc_display.dart';
import 'package:xenn_calculator/features/history/presentation/history_screen.dart';

import '../../support/test_app.dart';

Future<void> _pumpScreen(
  WidgetTester tester,
  AppDatabase database,
  Widget screen,
) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    withTestDatabase(
      database,
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

Future<void> _tapKeys(WidgetTester tester, List<String> labels) async {
  for (final label in labels) {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }
}

CalculatorState _state(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(CalculatorScreen)),
  );
  return container.read(calculatorControllerProvider);
}

void main() {
  testWidgets('computes an arithmetic expression with precedence', (
    tester,
  ) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['1', '+', '2', '×', '3', '=']);

    expect(_state(tester).result, '7');
    expect(
      find.descendant(of: find.byType(CalcDisplay), matching: find.text('7')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await _disposeTree(tester);
  });

  testWidgets('shows a typed division-by-zero error without crashing', (
    tester,
  ) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['1', '÷', '0', '=']);

    expect(
      find.descendant(
        of: find.byType(CalcDisplay),
        matching: find.text('Division by zero is undefined.'),
      ),
      findsOneWidget,
    );
    expect(_state(tester).result, isEmpty);
    expect(tester.takeException(), isNull);
    await _disposeTree(tester);
  });

  testWidgets('clear resets expression and result', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['5', '+', '3', '=']);
    expect(_state(tester).result, '8');

    await _tapKeys(tester, ['C']);
    expect(_state(tester).expression, isEmpty);
    expect(_state(tester).result, isEmpty);
    await _disposeTree(tester);
  });

  testWidgets('persists calculations across an app restart', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['1', '2', '+', '3', '=']);
    expect(_state(tester).result, '15');

    await _pumpScreen(tester, database, const HistoryScreen());

    expect(find.text('12+3'), findsOneWidget);
    expect(find.text('= 15'), findsOneWidget);
    await _disposeTree(tester);
  });

  testWidgets('favourites and deletes a saved calculation', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['9', '+', '1', '=']);

    await _pumpScreen(tester, database, const HistoryScreen());

    expect(find.text('9+1'), findsOneWidget);
    await tester.tap(find.byTooltip('Favourite'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No calculations yet'), findsOneWidget);
    await _disposeTree(tester);
  });

  testWidgets('evaluates scientific keys in degrees and records the unit', (
    tester,
  ) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['sin', '3', '0', ')', '=']);
    expect(_state(tester).result, '0.5');

    final saved = await database.select(database.calculations).get();
    expect(saved.single.mode, CalculationMode.scientific.name);
    expect(saved.single.angleUnit, AngleUnit.degrees.name);
    await _disposeTree(tester);
  });

  testWidgets('uses the persisted angle unit and precision', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    final settings = SettingsRepository(database);
    await settings.setAngleUnit(AngleUnit.radians);
    await settings.setFractionDigits(6);
    await _pumpScreen(tester, database, const CalculatorScreen());

    expect(find.text('RAD'), findsOneWidget);
    await _tapKeys(tester, ['sin⁻¹', '1', ')', '=']);
    expect(_state(tester).result, '1.570796');
    await _disposeTree(tester);
  });

  testWidgets('angle chip toggles between degrees and radians', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await tester.tap(find.text('DEG'));
    await tester.pumpAndSettle();
    expect(find.text('RAD'), findsOneWidget);
    expect(
      (await SettingsRepository(database).readCalculatorSettings()).angleUnit,
      AngleUnit.radians,
    );
    await _disposeTree(tester);
  });

  testWidgets('supports constants, implied multiplication and postfix keys', (
    tester,
  ) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['2', 'π', '=']);
    expect(_state(tester).result, '6.2831853072');

    await _tapKeys(tester, ['C', '3', 'x²', '+', '4', 'x!', '=']);
    expect(_state(tester).expression, '3^2+4!');
    expect(_state(tester).result, '33');

    await _tapKeys(tester, ['C', '4', '1/x', '=']);
    expect(_state(tester).result, '0.25');
    await _disposeTree(tester);
  });

  testWidgets('backspace removes a whole function opener', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['2', '×', 'cos']);
    expect(_state(tester).expression, '2*cos(');
    await _tapKeys(tester, ['⌫']);
    expect(_state(tester).expression, '2*');
    await _disposeTree(tester);
  });

  testWidgets('ignores operators and postfix keys without an operand', (
    tester,
  ) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    await _tapKeys(tester, ['×', 'x!', '%', '(', '+']);
    expect(_state(tester).expression, '(');
    await _tapKeys(tester, ['−', '5', ')', '6']);
    expect(_state(tester).expression, '(-5)*6');
    expect(
      find.descendant(
        of: find.byType(CalcDisplay),
        matching: find.text('(−5)×6'),
      ),
      findsOneWidget,
    );
    await _disposeTree(tester);
  });

  testWidgets('scientific panel can be hidden and shown', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpScreen(tester, database, const CalculatorScreen());

    expect(find.widgetWithText(FilledButton, 'sin'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide scientific functions'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'sin'), findsNothing);
    await tester.tap(find.byTooltip('Show scientific functions'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'sin'), findsOneWidget);
    await _disposeTree(tester);
  });

  testWidgets('lays out without overflow on a small phone', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    tester.view.physicalSize = const Size(360, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      withTestDatabase(
        database,
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: CalculatorScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Panel starts collapsed when nine rows do not fit comfortably.
    expect(find.widgetWithText(FilledButton, 'sin'), findsNothing);
    await _disposeTree(tester);
  });

  test('classifies expressions for history', () {
    expect(classifyExpression('1+2', AngleUnit.degrees), (
      mode: CalculationMode.standard,
      angleUnit: null,
    ));
    expect(classifyExpression('2^3', AngleUnit.degrees), (
      mode: CalculationMode.scientific,
      angleUnit: null,
    ));
    expect(classifyExpression('asin(1)', AngleUnit.radians), (
      mode: CalculationMode.scientific,
      angleUnit: AngleUnit.radians,
    ));
  });

  test('pretty-prints canonical expressions', () {
    expect(prettyExpression('2*sqrt(9)/asin(1)-3'), '2×√(9)÷sin⁻¹(1)−3');
  });
}
