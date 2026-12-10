// category_chip.dart
// زر اختيار التصنيف في نافذة إضافة المهمة

import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import '../theme/app_theme.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final TaskCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isSelected ? category.color.withValues(alpha: 0.12) : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? category.color : Colors.transparent, width: 2),
          ),
          child: Row(
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.title,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(
                    15,
                    weight: FontWeight.w600,
                    color: isSelected ? category.color : AppColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
