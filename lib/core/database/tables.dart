import 'package:drift/drift.dart';
import 'package:xenn_calculator/core/database/converters/utc_date_time_converter.dart';

@TableIndex(name: 'idx_calculations_created_at', columns: {#createdAt})
@TableIndex(name: 'idx_calculations_favorite', columns: {#isFavorite})
class Calculations extends Table {
  TextColumn get id => text()();
  TextColumn get expression => text()();
  TextColumn get result => text()();
  TextColumn get mode => text().withDefault(const Constant('standard'))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get hasError => boolean().withDefault(const Constant(false))();

  /// Angle unit used for trigonometric expressions ('degrees' or 'radians');
  /// null when the expression contains no trigonometric function. Added in
  /// schema version 2.
  TextColumn get angleUnit => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcDateTimeConverter())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
    'CHECK (length(trim(expression)) > 0)',
    "CHECK (mode IN ('standard', 'scientific', 'statistics'))",
  ];
}

@TableIndex(name: 'idx_formulas_category', columns: {#category})
@TableIndex(name: 'idx_formulas_favorite', columns: {#isFavorite})
class Formulas extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get equation => text()();
  TextColumn get description => text()();
  TextColumn get parametersJson => text()();
  TextColumn get exampleJson => text()();
  TextColumn get reference => text().nullable()();
  TextColumn get assumptions => text().nullable()();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isVerified => boolean().withDefault(const Constant(false))();
  IntColumn get usedCount => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get updatedAt => integer().map(const UtcDateTimeConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer().map(const UtcDateTimeConverter())();

  @override
  Set<Column> get primaryKey => {key};
}

@TableIndex(name: 'idx_search_cache_query', columns: {#query})
class SearchCache extends Table {
  TextColumn get id => text()();
  TextColumn get query => text()();
  TextColumn get resultsJson => text()();
  IntColumn get fetchedAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get expiresAt => integer().map(const UtcDateTimeConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

class PendingSync extends Table {
  TextColumn get id => text()();
  TextColumn get operation => text()();
  TextColumn get payloadJson => text()();
  IntColumn get createdAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
