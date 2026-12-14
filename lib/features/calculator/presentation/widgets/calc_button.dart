import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/theme/app_colors.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/core/theme/app_typography.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_key.dart';

class CalcButton extends StatelessWidget {
  const CalcButton({super.key, required this.keyDef, required this.onPressed});

  final CalcKey keyDef;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>() ?? AppColors.light;
    final isOperator =
        keyDef.type == CalcKeyType.operator ||
        keyDef.type == CalcKeyType.equals;

    return Semantics(
      button: true,
      label: keyDef.label,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _background(keyDef.type, colors),
          foregroundColor: keyDef.type == CalcKeyType.equals
              ? colors.equalsForeground
              : theme.colorScheme.onSurface,
          elevation: 0,
          minimumSize: const Size(
            AppSpacing.buttonMinWidth,
            AppSpacing.buttonMinHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
          textStyle: isOperator
              ? AppTypography.buttonLabel
              : AppTypography.buttonFunction,
        ),
        child: Text(keyDef.label),
      ),
    );
  }

  Color _background(CalcKeyType type, AppColors colors) {
    return switch (type) {
      CalcKeyType.digit => colors.digitButton,
      CalcKeyType.operator => colors.operatorButton,
      CalcKeyType.equals => colors.equalsButton,
      _ => colors.functionButton,
    };
  }
}
