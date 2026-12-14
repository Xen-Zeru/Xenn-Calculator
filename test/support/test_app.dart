import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/core/database/database_provider.dart';

AppDatabase createInMemoryDatabase() {
  return AppDatabase(NativeDatabase.memory());
}

Widget withTestDatabase(AppDatabase database, Widget child) {
  return ProviderScope(
    overrides: [databaseProvider.overrideWithValue(database)],
    child: child,
  );
}
