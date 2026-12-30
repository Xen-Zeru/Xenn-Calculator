import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:xenn_calculator/core/database/converters/utc_date_time_converter.dart';
import 'package:xenn_calculator/core/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Calculations, Formulas, Settings, SearchCache, PendingSync],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'xenn_calculator'));

  static const int currentSchemaVersion = 2;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) async => migrator.createAll(),
      onUpgrade: (migrator, from, to) async {
        if (from < 1 || from >= to || to != currentSchemaVersion) {
          throw UnsupportedError(
            'No migration registered from schema version $from to $to.',
          );
        }
        if (from < 2) {
          await migrator.addColumn(calculations, calculations.angleUnit);
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
