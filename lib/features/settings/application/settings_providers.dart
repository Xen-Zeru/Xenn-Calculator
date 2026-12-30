import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xenn_calculator/core/database/database_provider.dart';
import 'package:xenn_calculator/features/settings/data/settings_repository.dart';
import 'package:xenn_calculator/features/settings/domain/calculator_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(databaseProvider));
});

final calculatorSettingsStreamProvider = StreamProvider<CalculatorSettings>((
  ref,
) {
  return ref.watch(settingsRepositoryProvider).watchCalculatorSettings();
});

/// Current calculator settings; defaults while the database is loading.
final calculatorSettingsProvider = Provider<CalculatorSettings>((ref) {
  return ref.watch(calculatorSettingsStreamProvider).value ??
      CalculatorSettings.defaults;
});
