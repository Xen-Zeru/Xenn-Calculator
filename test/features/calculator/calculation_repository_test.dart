import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';
import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/features/calculator/data/calculation_repository.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_entry.dart';

import '../../support/test_app.dart';

void main() {
  late AppDatabase database;
  late CalculationRepository repository;

  setUp(() {
    database = createInMemoryDatabase();
    repository = CalculationRepository(database, const Uuid());
  });

  tearDown(() async {
    await database.close();
  });

  test('saves an entry that can be watched locally', () async {
    final saved = await repository.save(expression: '2+2', result: '4');

    expect(saved.id, isNotEmpty);
    expect(saved.mode, CalculationMode.standard);
    expect(saved.hasError, isFalse);
    expect(saved.createdAt.isUtc, isTrue);

    final entries = await repository.watchRecent().first;
    expect(entries, hasLength(1));
    expect(entries.single.expression, '2+2');
    expect(entries.single.result, '4');
  });

  test('orders the most recent calculation first', () async {
    await repository.save(expression: '1+1', result: '2');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repository.save(expression: '2+2', result: '4');

    final entries = await repository.watchRecent().first;
    expect(entries.map((entry) => entry.expression), ['2+2', '1+1']);
  });

  test('toggles favourite and deletes by id', () async {
    final saved = await repository.save(expression: '3+3', result: '6');

    await repository.toggleFavorite(saved.id);
    var entries = await repository.watchRecent().first;
    expect(entries.single.isFavorite, isTrue);

    await repository.toggleFavorite(saved.id);
    entries = await repository.watchRecent().first;
    expect(entries.single.isFavorite, isFalse);

    await repository.delete(saved.id);
    entries = await repository.watchRecent().first;
    expect(entries, isEmpty);
  });

  test('clearAll removes everything', () async {
    await repository.save(expression: '1+1', result: '2');
    await repository.save(expression: '2+2', result: '4');

    await repository.clearAll();

    expect(await repository.watchRecent().first, isEmpty);
  });
}
