import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xenn_calculator/core/theme/app_spacing.dart';
import 'package:xenn_calculator/features/calculator/domain/angle_unit.dart';
import 'package:xenn_calculator/features/calculator/domain/calculator_precision.dart';
import 'package:xenn_calculator/features/settings/application/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(calculatorSettingsProvider);
    final repository = ref.read(settingsRepositoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Calculation', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _SettingBlock(
            title: 'Angle unit',
            description:
                'Used by sin, cos and tan inputs and by the results of '
                'sin⁻¹, cos⁻¹ and tan⁻¹.',
            child: SegmentedButton<AngleUnit>(
              segments: const [
                ButtonSegment(value: AngleUnit.degrees, label: Text('Degrees')),
                ButtonSegment(value: AngleUnit.radians, label: Text('Radians')),
              ],
              selected: {settings.angleUnit},
              onSelectionChanged: (selection) =>
                  repository.setAngleUnit(selection.single),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingBlock(
            title: 'Decimal places',
            description:
                'Results are rounded once, at the end, to this many decimal '
                'places. Functions such as sin, ln and √ are accurate to about '
                '15 significant digits.',
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final digits in CalculatorPrecision.presets)
                  ButtonSegment(value: digits, label: Text('$digits')),
              ],
              selected: {settings.fractionDigits},
              onSelectionChanged: (selection) =>
                  repository.setFractionDigits(selection.single),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme'),
            subtitle: const Text(
              'Follows the system light or dark setting. Manual selection is '
              'planned for Phase 5.',
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(width: double.infinity, child: child),
      ],
    );
  }
}
