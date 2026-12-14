import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/widgets/phase_placeholder.dart';

class FormulaBrowserScreen extends StatelessWidget {
  const FormulaBrowserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholder(
      title: 'Offline Formula Library',
      phase: 'Phase 3',
      description:
          'Categorised, verified formulas with variable definitions, '
          'worked examples, references, and assumptions available offline.',
      icon: Icons.menu_book_outlined,
    );
  }
}
