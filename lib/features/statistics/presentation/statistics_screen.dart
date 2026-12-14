import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/widgets/phase_placeholder.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholder(
      title: 'Statistical Calculator',
      phase: 'Phase 3',
      description:
          'Descriptive statistics, dispersion, position measures, '
          'correlation, and linear regression from entered datasets.',
      icon: Icons.bar_chart_outlined,
    );
  }
}
