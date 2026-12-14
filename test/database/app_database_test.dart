import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('creates all tables on an empty database', () async {
    final result = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
        .get();
    final names = result.map((row) => row.read<String>('name')).toList();
    expect(names, contains('calculations'));
    expect(names, contains('formulas'));
    expect(names, contains('settings'));
    expect(names, contains('search_cache'));
    expect(names, contains('pending_sync'));
  });

  test('persists a calculation with UTC timestamp and default mode', () async {
    final createdAt = DateTime.utc(2026, 12, 14, 9, 30);
    await database
        .into(database.calculations)
        .insert(
          CalculationsCompanion.insert(
            id: 'calc-1',
            expression: '2 + 2',
            result: '4',
            createdAt: createdAt,
          ),
        );

    final rows = await database.select(database.calculations).get();
    expect(rows, hasLength(1));
    expect(rows.single.expression, '2 + 2');
    expect(rows.single.result, '4');
    expect(rows.single.mode, 'standard');
    expect(rows.single.isFavorite, isFalse);
    expect(rows.single.hasError, isFalse);
    expect(rows.single.createdAt.toUtc(), createdAt);
  });

  test('enforces non-empty expression constraint', () async {
    await expectLater(
      database
          .into(database.calculations)
          .insert(
            CalculationsCompanion.insert(
              id: 'calc-bad',
              expression: '   ',
              result: '0',
              createdAt: DateTime.utc(2026),
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('rejects unknown calculation mode', () async {
    await expectLater(
      database
          .into(database.calculations)
          .insert(
            CalculationsCompanion.insert(
              id: 'calc-bad-mode',
              expression: '1+1',
              result: '2',
              mode: const Value('unknown'),
              createdAt: DateTime.utc(2026),
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });
}
