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
    final isScientific = switch (keyDef.type) {
      CalcKeyType.function ||
      CalcKeyType.constant ||
      CalcKeyType.power ||
      CalcKeyType.postfix => true,
      _ => false,
    };

    return Semantics(
      button: true,
      label: keyDef.semanticLabel ?? keyDef.label,
      excludeSemantics: true,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _background(keyDef.type, colors),
          foregroundColor: keyDef.type == CalcKeyType.equals
              ? colors.equalsForeground
              : theme.colorScheme.onSurface,
          elevation: 0,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
          textStyle: isScientific
              ? AppTypography.buttonFunction
              : AppTypography.buttonLabel,
        ),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(keyDef.label)),
      ),
    );
  }

  Color _background(CalcKeyType type, AppColors colors) {
    return switch (type) {
      CalcKeyType.digit || CalcKeyType.decimal => colors.digitButton,
      CalcKeyType.operator => colors.operatorButton,
      CalcKeyType.equals => colors.equalsButton,
      _ => colors.functionButton,
    };
  }
}
