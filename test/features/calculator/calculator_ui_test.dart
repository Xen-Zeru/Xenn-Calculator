import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/core/theme/app_theme.dart';
import 'package:xenn_calculator/features/calculator/application/calculator_providers.dart';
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
}
