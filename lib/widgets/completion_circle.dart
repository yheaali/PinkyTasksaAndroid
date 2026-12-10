// completion_circle.dart
// دائرة الإنجاز: قلب أبيض داخل دائرة وردية عند الاكتمال (مع نبضة لطيفة)

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CompletionCircle extends StatelessWidget {
  const CompletionCircle({super.key, required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // الإطار الوردي الفاتح (قبل الإنجاز)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isDone ? 0 : 1,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accent, width: 2.5),
              ),
            ),
          ),
          // الدائرة الوردية الغامقة + القلب
          AnimatedScale(
            scale: isDone ? 1 : 0.2,
            duration: const Duration(milliseconds: 450),
            curve: Curves.elasticOut,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isDone ? 1 : 0,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.deepPink,
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.favorite_rounded, size: 15, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
