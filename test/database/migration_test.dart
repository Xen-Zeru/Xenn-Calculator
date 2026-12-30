import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/core/database/app_database.dart';

/// Schema version 1 of the `calculations` table, as shipped in Phase 1.
const String _calculationsV1 = '''
CREATE TABLE "calculations" (
  "id" TEXT NOT NULL,
  "expression" TEXT NOT NULL,
  "result" TEXT NOT NULL,
  "mode" TEXT NOT NULL DEFAULT 'standard',
  "is_favorite" INTEGER NOT NULL DEFAULT 0 CHECK ("is_favorite" IN (0, 1)),
  "has_error" INTEGER NOT NULL DEFAULT 0 CHECK ("has_error" IN (0, 1)),
  "created_at" INTEGER NOT NULL,
  PRIMARY KEY ("id"),
  CHECK (length(trim(expression)) > 0),
  CHECK (mode IN ('standard', 'scientific', 'statistics'))
)''';

void main() {
  test('upgrades schema 1 to 2 and keeps existing calculations', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(_calculationsV1);
          raw.execute(
            "INSERT INTO calculations (id, expression, result, created_at) "
            "VALUES ('old-1', '1+1', '2', 0)",
          );
          raw.userVersion = 1;
        },
      ),
    );
    addTearDown(database.close);

    final rows = await database.select(database.calculations).get();
    expect(rows, hasLength(1));
    expect(rows.single.id, 'old-1');
    expect(rows.single.expression, '1+1');
    expect(rows.single.angleUnit, isNull);

    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), AppDatabase.currentSchemaVersion);
  });
}
