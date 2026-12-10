// task_row.dart
// بطاقة المهمة: الضغط على البطاقة = تعديل، الضغط على الدائرة = إنجاز

import 'package:material_ui/material_ui.dart';

import '../data/task_store.dart';
import '../models/task_item.dart';
import '../services/haptics.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import 'completion_circle.dart';

class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task, this.onEdit});

  final TaskItem task;
  final VoidCallback? onEdit;

  void _toggle() {
    // اهتزاز نجاح عند الإنجاز، ولمسة خفيفة عند الإلغاء
    task.isCompleted ? Haptics.light() : Haptics.success();
    TaskStore.instance.toggle(task);
  }

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    final category = task.category;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: done ? 0.8 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
          child: Ink(
            decoration: AppTheme.cardDecoration(),
            padding: const EdgeInsetsDirectional.only(start: 16, end: 6, top: 10, bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: AppTheme.headline.copyWith(
                          color: done ? AppColors.secondaryText : AppColors.primaryText,
                          decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
                          decorationColor: AppColors.accent,
                          decorationThickness: 2,
                        ),
                        child: Text(task.title),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          // شارة التصنيف
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: category.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              '${category.emoji} ${category.title}',
                              style: AppTheme.caption.copyWith(color: category.color),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(formatTime(task.dueDate), style: AppTheme.caption),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // دائرة الإنجاز بمساحة ضغط مريحة
                Semantics(
                  button: true,
                  label: done ? 'إلغاء الإنجاز' : 'إنجاز المهمة',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggle,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(child: CompletionCircle(isDone: done)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
