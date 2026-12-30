import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';
import 'package:xenn_calculator/features/settings/domain/calculator_settings.dart';

/// Stores preferences in the Drift `settings` key/value table.
///
/// Stored values are validated on read; anything unknown or out of range
/// falls back to the default so a corrupted row can never break evaluation.
class SettingsRepository {
  const SettingsRepository(this._database);

  static const String angleUnitKey = 'angle_unit';
  static const String fractionDigitsKey = 'fraction_digits';

  final AppDatabase _database;

  Stream<CalculatorSettings> watchCalculatorSettings() {
    return _database
        .select(_database.settings)
        .watch()
        .map((rows) => parse({for (final row in rows) row.key: row.value}));
  }

  Future<CalculatorSettings> readCalculatorSettings() async {
    final rows = await _database.select(_database.settings).get();
    return parse({for (final row in rows) row.key: row.value});
  }

  Future<void> setAngleUnit(AngleUnit unit) => _write(angleUnitKey, unit.name);

  Future<void> setFractionDigits(int digits) {
    if (!CalculatorPrecision.presets.contains(digits)) {
      throw ArgumentError.value(
        digits,
        'digits',
        'must be one of ${CalculatorPrecision.presets}',
      );
    }
    return _write(fractionDigitsKey, '$digits');
  }

  static CalculatorSettings parse(Map<String, String> values) {
    final angleUnit = AngleUnit.values.firstWhere(
      (unit) => unit.name == values[angleUnitKey],
      orElse: () => CalculatorSettings.defaults.angleUnit,
    );
    final storedDigits = int.tryParse(values[fractionDigitsKey] ?? '');
    final fractionDigits =
        storedDigits != null &&
            CalculatorPrecision.presets.contains(storedDigits)
        ? storedDigits
        : CalculatorSettings.defaults.fractionDigits;
    return CalculatorSettings(
      angleUnit: angleUnit,
      fractionDigits: fractionDigits,
    );
  }

  Future<void> _write(String key, String value) async {
    await _database
        .into(_database.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: key,
            value: value,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }
}
