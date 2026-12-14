import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/app/app.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('application renders without errors', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = createInMemoryDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      withTestDatabase(database, const XennCalculatorApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
