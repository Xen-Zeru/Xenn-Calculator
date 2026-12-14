import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/theme/app_colors.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/core/theme/app_typography.dart';

class CalcDisplay extends StatelessWidget {
  const CalcDisplay({
    super.key,
    required this.expression,
    required this.result,
    required this.errorMessage,
  });

  final String expression;
  final String result;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>() ?? AppColors.light;

    return Semantics(
      container: true,
      label: errorMessage ?? 'Result $result',
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 132),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.displayBackground,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: colors.historyDivider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                expression.isEmpty ? '0' : expression,
                style: AppTypography.mathExpression.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (errorMessage != null)
              Text(
                errorMessage!,
                textAlign: TextAlign.right,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              )
            else
              Text(
                result.isEmpty ? '0' : result,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.mathDisplay.copyWith(
                  color: colors.resultForeground,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
