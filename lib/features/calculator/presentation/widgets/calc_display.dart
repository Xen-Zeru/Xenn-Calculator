import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/theme/app_colors.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/core/theme/app_typography.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/presentation/expression_display.dart';

class CalcDisplay extends StatelessWidget {
  const CalcDisplay({
    super.key,
    required this.expression,
    required this.result,
    required this.errorMessage,
    this.angleUnit = AngleUnit.degrees,
    this.fractionDigits,
    this.showScientific,
    this.onToggleAngleUnit,
    this.onToggleScientific,
  });

  final String expression;
  final String result;
  final String? errorMessage;
  final AngleUnit angleUnit;
  final int? fractionDigits;
  final bool? showScientific;
  final VoidCallback? onToggleAngleUnit;
  final VoidCallback? onToggleScientific;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>() ?? AppColors.light;
    final shownExpression = prettyExpression(expression);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.displayBackground,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: colors.historyDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusBar(
            angleUnit: angleUnit,
            fractionDigits: fractionDigits,
            showScientific: showScientific,
            onToggleAngleUnit: onToggleAngleUnit,
            onToggleScientific: onToggleScientific,
          ),
          Semantics(
            label:
                'Expression ${shownExpression.isEmpty ? 'empty' : shownExpression}',
            excludeSemantics: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                shownExpression.isEmpty ? '0' : shownExpression,
                style: AppTypography.mathExpression.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            label: errorMessage ?? 'Result ${result.isEmpty ? '0' : result}',
            excludeSemantics: true,
            child: errorMessage != null
                ? Text(
                    errorMessage!,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: SelectableText(
                      result.isEmpty ? '0' : result,
                      maxLines: 1,
                      style: AppTypography.mathDisplay.copyWith(
                        color: colors.resultForeground,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.angleUnit,
    required this.fractionDigits,
    required this.showScientific,
    required this.onToggleAngleUnit,
    required this.onToggleScientific,
  });

  final AngleUnit angleUnit;
  final int? fractionDigits;
  final bool? showScientific;
  final VoidCallback? onToggleAngleUnit;
  final VoidCallback? onToggleScientific;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        if (onToggleAngleUnit != null)
          Tooltip(
            message: 'Switch angle unit',
            child: TextButton(
              onPressed: onToggleAngleUnit,
              child: Text(angleUnit.label),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(angleUnit.label, style: labelStyle),
          ),
        if (fractionDigits != null)
          Text('$fractionDigits dp', style: labelStyle),
        const Spacer(),
        if (showScientific != null && onToggleScientific != null)
          IconButton(
            tooltip: showScientific!
                ? 'Hide scientific functions'
                : 'Show scientific functions',
            icon: Icon(showScientific! ? Icons.expand_more : Icons.functions),
            onPressed: onToggleScientific,
          ),
      ],
    );
  }
}
