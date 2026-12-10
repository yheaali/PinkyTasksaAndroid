// task_list.dart
// قائمة المهام مع السحب للحذف (تُستخدم في اليوم والتقويم)

import 'package:material_ui/material_ui.dart';

import '../data/task_store.dart';
import '../models/task_item.dart';
import '../services/haptics.dart';
import '../theme/app_theme.dart';
import 'task_row.dart';

class TaskList extends StatelessWidget {
  const TaskList({super.key, required this.tasks, required this.onEdit});

  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final task in tasks)
          Padding(
            key: ValueKey(task.id),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Dismissible(
              key: ValueKey('dismiss-${task.id}'),
              // السحب من الحافة (مثل iOS) لحذف المهمة
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                Haptics.light();
                TaskStore.instance.delete(task);
              },
              background: const _DeleteBackground(),
              child: TaskRow(task: task, onEdit: () => onEdit(task)),
            ),
          ),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsetsDirectional.only(end: 24),
      decoration: BoxDecoration(
        color: AppColors.deepPink,
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.delete_rounded, color: Colors.white),
          const SizedBox(width: 6),
          Text('حذف', style: AppTheme.font(15, weight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}
