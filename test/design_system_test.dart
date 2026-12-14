import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xenn_calculator/core/theme/app_colors.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/core/theme/app_theme.dart';
import 'package:xenn_calculator/core/theme/app_typography.dart';

void main() {
  group('AppTheme', () {
    test('provides distinct light and dark themes', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();

      expect(light.colorScheme.brightness, Brightness.light);
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);
    });

    test('registers calculator color extension in both themes', () {
      final lightColors = AppTheme.light().extension<AppColors>();
      final darkColors = AppTheme.dark().extension<AppColors>();

      expect(lightColors, isNotNull);
      expect(darkColors, isNotNull);
      expect(
        lightColors!.displayBackground,
        isNot(darkColors!.displayBackground),
      );
      expect(lightColors.equalsButton, darkColors.equalsButton);
    });
  });

  group('design tokens', () {
    test('spacing scale is ascending and positive', () {
      expect(AppSpacing.xs, lessThan(AppSpacing.sm));
      expect(AppSpacing.sm, lessThan(AppSpacing.md));
      expect(AppSpacing.md, lessThan(AppSpacing.lg));
      expect(AppSpacing.lg, lessThan(AppSpacing.xl));
      expect(AppSpacing.xl, lessThan(AppSpacing.xxl));
    });

    test('touch targets meet the 48dp minimum', () {
      expect(AppSpacing.buttonMinWidth, greaterThanOrEqualTo(48));
      expect(AppSpacing.buttonMinHeight, greaterThanOrEqualTo(48));
    });

    test('math typography uses a monospace family', () {
      expect(AppTypography.mathDisplay.fontFamily, 'monospace');
      expect(AppTypography.mathExpression.fontFamily, 'monospace');
      expect(AppTypography.buttonLabel.fontSize, greaterThan(16));
    });
  });

  group('AppColors', () {
    test('copyWith overrides only the provided value', () {
      final modified = AppColors.light.copyWith(
        digitButton: const Color(0xFF000000),
      );
      expect(modified.digitButton, const Color(0xFF000000));
      expect(modified.functionButton, AppColors.light.functionButton);
    });

    test('lerp at zero and one returns the endpoints', () {
      final start = AppColors.light;
      final end = AppColors.dark;
      expect(start.lerp(end, 0).digitButton, start.digitButton);
      expect(start.lerp(end, 1).digitButton, end.digitButton);
    });
  });
}
