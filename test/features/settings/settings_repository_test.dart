import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/settings/data/settings_repository.dart';
import 'package:xenn_calculator/features/settings/domain/calculator_settings.dart';

import '../../support/test_app.dart';

void main() {
  test('returns defaults on an empty database', () async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    final repository = SettingsRepository(database);

    expect(
      await repository.readCalculatorSettings(),
      CalculatorSettings.defaults,
    );
  });

  test('persists angle unit and precision', () async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    final repository = SettingsRepository(database);

    await repository.setAngleUnit(AngleUnit.radians);
    await repository.setFractionDigits(12);
    await repository.setFractionDigits(6);

    expect(
      await repository.readCalculatorSettings(),
      const CalculatorSettings(angleUnit: AngleUnit.radians, fractionDigits: 6),
    );
  });

  test('emits updates to watchers', () async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    final repository = SettingsRepository(database);

    final emitted = repository.watchCalculatorSettings();
    final expectation = expectLater(
      emitted.map((settings) => settings.angleUnit),
      emitsThrough(AngleUnit.radians),
    );
    await repository.setAngleUnit(AngleUnit.radians);
    await expectation;
  });

  test('rejects precision outside the presets', () async {
    final database = createInMemoryDatabase();
    addTearDown(database.close);
    final repository = SettingsRepository(database);

    expect(() => repository.setFractionDigits(7), throwsArgumentError);
    expect(() => repository.setFractionDigits(-1), throwsArgumentError);
  });

  test('falls back to defaults for corrupted stored values', () {
    expect(
      SettingsRepository.parse({
        SettingsRepository.angleUnitKey: 'gradians',
        SettingsRepository.fractionDigitsKey: '99',
      }),
      CalculatorSettings.defaults,
    );
    expect(
      SettingsRepository.parse({SettingsRepository.fractionDigitsKey: 'x'}),
      CalculatorSettings.defaults,
    );
  });
}
