// filter_chips.dart
// أزرار الفلترة (الكل، المتبقية، المنجزة)

import 'package:material_ui/material_ui.dart';

import '../services/haptics.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';

enum TaskFilter {
  all('الكل'),
  remaining('المتبقية'),
  done('المنجزة');

  const TaskFilter(this.title);
  final String title;
}

class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.selected,
    required this.count,
    required this.onSelect,
  });

  final TaskFilter selected;
  final int Function(TaskFilter) count;
  final ValueChanged<TaskFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in TaskFilter.values)
          GestureDetector(
            onTap: () {
              if (item != selected) Haptics.selection();
              onSelect(item);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: item == selected ? AppColors.accent.withValues(alpha: 0.35) : AppColors.card,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '${item.title} · ${arabicNumber(count(item))}',
                style: AppTheme.font(
                  15,
                  weight: FontWeight.w600,
                  color: item == selected ? AppColors.deepPink : AppColors.secondaryText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
