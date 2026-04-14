import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager/features/tasks/domain/usecases/get_tasks.dart';
import 'package:task_manager/features/tasks/presentation/providers/task_provider.dart';

class TaskFilterBar extends StatelessWidget {
  const TaskFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final activeFilter = provider.activeFilter;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            label: 'Todas',
            isSelected: activeFilter == TaskFilter.all,
            onTap: () => provider.setFilter(TaskFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Pendentes',
            isSelected: activeFilter == TaskFilter.pending,
            onTap: () => provider.setFilter(TaskFilter.pending),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Concluídas',
            isSelected: activeFilter == TaskFilter.completed,
            onTap: () => provider.setFilter(TaskFilter.completed),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: theme.colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
