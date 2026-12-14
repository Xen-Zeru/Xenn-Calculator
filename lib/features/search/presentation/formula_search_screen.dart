import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/widgets/phase_placeholder.dart';

class FormulaSearchScreen extends StatelessWidget {
  const FormulaSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholder(
      title: 'Online Formula Discovery',
      phase: 'Phase 4',
      description:
          'Search educational references through the protected backend '
          'using Tavily, with source attribution and local caching. Results '
          'remain unverified until mathematically reviewed.',
      icon: Icons.travel_explore_outlined,
    );
  }
}
