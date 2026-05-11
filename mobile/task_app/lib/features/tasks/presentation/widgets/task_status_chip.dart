import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/task_model.dart';

class TaskStatusChip extends StatelessWidget {
  final TaskStatus status;

  const TaskStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      TaskStatus.pending => (
          AppColors.statusPending.withValues(alpha: 0.15),
          AppColors.statusPending,
        ),
      TaskStatus.inProgress => (
          AppColors.statusInProgress.withValues(alpha: 0.15),
          AppColors.statusInProgress,
        ),
      TaskStatus.completed => (
          AppColors.statusCompleted.withValues(alpha: 0.15),
          AppColors.statusCompleted,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}
