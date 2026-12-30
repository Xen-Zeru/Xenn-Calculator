import 'package:drift/drift.dart';
import 'package:xenn_calculator/core/database/app_database.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculation_entry.dart';

extension CalculationEntryMapping on CalculationEntry {
  CalculationsCompanion toCompanion() {
    return CalculationsCompanion(
      id: Value(id),
      expression: Value(expression),
      result: Value(result),
      mode: Value(mode.name),
      isFavorite: Value(isFavorite),
      hasError: Value(hasError),
      createdAt: Value(createdAt),
      angleUnit: Value(angleUnit?.name),
    );
  }
}

extension CalculationRowMapping on Calculation {
  CalculationEntry toEntry() {
    return CalculationEntry(
      id: id,
      expression: expression,
      result: result,
      mode: CalculationMode.values.firstWhere(
        (value) => value.name == mode,
        orElse: () => CalculationMode.standard,
      ),
      isFavorite: isFavorite,
      hasError: hasError,
      createdAt: createdAt,
      angleUnit: AngleUnit.values
          .where((unit) => unit.name == angleUnit)
          .firstOrNull,
    );
  }
}
