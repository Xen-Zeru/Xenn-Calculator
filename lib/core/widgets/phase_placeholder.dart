import 'package:flutter/material.dart';
import 'package:xenn_calculator/core/widgets/app_empty_state.dart';

class PhasePlaceholder extends StatelessWidget {
  const PhasePlaceholder({
    super.key,
    required this.title,
    required this.phase,
    required this.description,
    required this.icon,
  });

  final String title;
  final String phase;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: icon,
      title: title,
      message: description,
      action: Chip(
        label: Text('Planned for $phase'),
        avatar: const Icon(Icons.schedule, size: 18),
      ),
    );
  }
}
