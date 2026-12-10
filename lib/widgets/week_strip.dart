// week_strip.dart
// شريط الأيام الأسبوعي (من السبت إلى الجمعة)

import 'package:material_ui/material_ui.dart';

import '../services/haptics.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.selectedDate, required this.onSelect});

  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final day in currentWeekDays()) ...[
          Expanded(child: _DayPill(day: day, selectedDate: selectedDate, onSelect: onSelect)),
          if (day.weekday != DateTime.friday) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({required this.day, required this.selectedDate, required this.onSelect});

  final DateTime day;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = isSameDay(day, selectedDate);
    final today = isToday(day);
    final color = selected ? Colors.white : AppColors.secondaryText;

    return GestureDetector(
      onTap: () {
        if (!selected) Haptics.selection();
        onSelect(day);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.deepPink : AppColors.card,
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(
              color: selected ? AppColors.deepPink.withValues(alpha: 0.3) : AppColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(shortDayName(day), style: AppTheme.font(11, weight: FontWeight.w500, color: color)),
            ),
            const SizedBox(height: 2),
            Text(arabicNumber(day.day), style: AppTheme.font(17, weight: FontWeight.w700, color: color)),
            const SizedBox(height: 4),
            // نقطة صغيرة تحت اليوم الحالي
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: today && !selected ? AppColors.deepPink : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
