import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/core/theme/app_typography.dart';
import 'package:xenn_calculator/core/widgets/app_empty_state.dart';
import 'package:xenn_calculator/core/widgets/app_error_state.dart';
import 'package:xenn_calculator/core/widgets/app_loading_state.dart';
import 'package:xenn_calculator/features/calculator/application/calculator_providers.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/presentation/expression_display.dart';

class CalculationHistoryList extends ConsumerWidget {
  const CalculationHistoryList({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'All saved calculations on this device will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(calculationRepositoryProvider).clearAll();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(recentCalculationsProvider);

    return asyncEntries.when(
      data: (entries) {
        if (entries.isEmpty) {
          return const AppEmptyState(
            icon: Icons.history_outlined,
            title: 'No calculations yet',
            message:
                'Completed calculations are stored on this device and '
                'remain available offline.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: () => _confirmClear(context, ref),
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return ListTile(
                    dense: true,
                    title: Text(
                      prettyExpression(entry.expression),
                      style: AppTypography.mathExpression,
                    ),
                    subtitle: Row(
                      children: [
                        Flexible(child: Text('= ${entry.result}')),
                        if (entry.angleUnit != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _UnitBadge(label: entry.angleUnit!.label),
                        ],
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            entry.isFavorite
                                ? Icons.star
                                : Icons.star_border_outlined,
                          ),
                          tooltip: 'Favourite',
                          onPressed: () => ref
                              .read(calculationRepositoryProvider)
                              .toggleFavorite(entry.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete',
                          onPressed: () => ref
                              .read(calculationRepositoryProvider)
                              .delete(entry.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const AppLoadingState(),
      error: (error, stackTrace) =>
          AppErrorState(message: 'Could not load calculation history: $error'),
    );
  }
}

class _UnitBadge extends StatelessWidget {
  const _UnitBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      child: Text(
        label,
        semanticsLabel: label == 'DEG' ? 'degrees' : 'radians',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
