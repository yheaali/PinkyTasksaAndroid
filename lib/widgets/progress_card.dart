// progress_card.dart
// بطاقة التقدم العلوية بتدرج وردي + دائرة النسبة

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import 'progress_ring.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.completed, required this.total});

  final int completed;
  final int total;

  double get _progress => total == 0 ? 0 : completed / total;

  String get _headline {
    if (total == 0) return 'يوم جديد بانتظاركِ 🌷';
    if (completed == total) return 'يا سلام! أنجزتِ كل مهامكِ 🎉';
    return 'أبدعتِ يا جميلة! أنجزتِ ${arabicNumber(completed)} من ${arabicNumber(total)} مهام ✨';
  }

  String get _subtitle {
    if (total == 0) return 'أضيفي أول مهمة من زر +';
    if (completed == total) return 'خذي وقتاً لنفسكِ، تستاهلين 💕';
    return 'باقي ${arabicNumber(total - completed)} مهام، استمري يا بطلة';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.pinkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.glow(),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_headline, style: AppTheme.font(17, weight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  _subtitle,
                  style: AppTheme.font(15, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(progress: _progress, size: 74, lineWidth: 8),
        ],
      ),
    );
  }
}
