import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/app/app.dart';
import 'package:xenn_calculator/app/routes.dart';
import 'package:xenn_calculator/core/database/app_database.dart';

import 'support/test_app.dart';

Future<void> _pumpApp(WidgetTester tester, AppDatabase database) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    withTestDatabase(database, const XennCalculatorApp()),
  );
  await tester.pumpAndSettle();
}

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

void main() {
  test('route paths are unique and absolute', () {
    expect(AppRoutes.all, hasLength(6));
    expect(AppRoutes.all.toSet(), hasLength(AppRoutes.all.length));
    for (final route in AppRoutes.all) {
      expect(route, startsWith('/'));
      expect(route, isNot(endsWith('/')));
    }
  });

  testWidgets('opens on the calculator branch', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpApp(tester, database);

    expect(find.text('Xenn Calculator'), findsOneWidget);
    expect(find.text('='), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    await _disposeTree(tester);
  });

  testWidgets('navigates between bottom navigation branches', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpApp(tester, database);

    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Statistical Calculator'), findsOneWidget);

    await tester.tap(find.text('Formulas'));
    await tester.pumpAndSettle();
    expect(find.text('Offline Formula Library'), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Online Formula Discovery'), findsOneWidget);

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    expect(find.text('='), findsOneWidget);
    await _disposeTree(tester);
  });

  testWidgets('opens settings from the app bar', (tester) async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await _pumpApp(tester, database);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Preferences'), findsOneWidget);
    await _disposeTree(tester);
  });
}
