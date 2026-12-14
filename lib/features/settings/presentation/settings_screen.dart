import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/widgets/phase_placeholder.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const PhasePlaceholder(
        title: 'Preferences',
        phase: 'Phase 5',
        description:
            'Theme selection, angle unit, display precision, number '
            'formatting, and data export/import controls.',
        icon: Icons.tune_outlined,
      ),
    );
  }
}
