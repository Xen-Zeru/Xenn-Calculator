import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/features/calculator/data/calculation_mapping.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_entry.dart';

class CalculationRepository {
  const CalculationRepository(this._database, this._uuid);

  final AppDatabase _database;
  final Uuid _uuid;

  Future<CalculationEntry> save({
    required String expression,
    required String result,
    CalculationMode mode = CalculationMode.standard,
    bool hasError = false,
    AngleUnit? angleUnit,
  }) async {
    final entry = CalculationEntry(
      id: _uuid.v4(),
      expression: expression,
      result: result,
      mode: mode,
      isFavorite: false,
      hasError: hasError,
      createdAt: DateTime.now().toUtc(),
      angleUnit: angleUnit,
    );
    await _database.into(_database.calculations).insert(entry.toCompanion());
    return entry;
  }

  Stream<List<CalculationEntry>> watchRecent({int limit = 50}) {
    final query = _database.select(_database.calculations)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
      ..limit(limit);
    return query.watch().map(
      (rows) => rows.map((row) => row.toEntry()).toList(growable: false),
    );
  }

  Future<void> toggleFavorite(String id) async {
    final entry = await (_database.select(
      _database.calculations,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (entry == null) return;
    await (_database.update(_database.calculations)
          ..where((table) => table.id.equals(id)))
        .write(CalculationsCompanion(isFavorite: Value(!entry.isFavorite)));
  }

  Future<void> delete(String id) async {
    await (_database.delete(
      _database.calculations,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<void> clearAll() async {
    await _database.delete(_database.calculations).go();
  }
}
