// empty_state.dart
// حالة عدم وجود مهام

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({super.key, this.message = 'اضغطي على زر + لإضافة مهمة جديدة'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome, size: 34, color: AppColors.accent),
          const SizedBox(height: 10),
          Text('لا توجد مهام هنا', style: AppTheme.headline.copyWith(color: AppColors.deepPink)),
          const SizedBox(height: 4),
          Text(message, style: AppTheme.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
