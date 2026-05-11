import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/task_model.dart';

class TaskEmptyView extends StatelessWidget {
  final TaskStatus? filter;

  const TaskEmptyView({super.key, this.filter});

  @override
  Widget build(BuildContext context) {
    final msg = filter == null
        ? 'Даалгавар байхгүй байна.\n+ дарж анхны даалгавраа нэмнэ үү.'
        : '${filter!.label} даалгавар байхгүй байна.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.checklist_rounded,
              size: 56,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
