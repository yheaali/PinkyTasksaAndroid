// stats_screen.dart
// تبويب إنجازاتي: نسبة الإنجاز الأسبوعية، رسم أيام الأسبوع،
// الأيام المتتالية (Streak)، التصنيف المفضل، وعبارات تشجيعية

import 'package:material_ui/material_ui.dart';

import '../data/settings_store.dart';
import '../data/task_store.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/progress_ring.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([TaskStore.instance, SettingsStore.instance]),
      builder: (context, _) {
        final stats = _Stats(TaskStore.instance.all);
        final name = SettingsStore.instance.trimmedName;

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              Text(name.isEmpty ? 'إنجازاتي' : 'إنجازات $name', style: AppTheme.largeTitle),
              const SizedBox(height: 16),
              _WeeklyCard(stats: stats),
              const SizedBox(height: 16),
              _WeekChart(stats: stats),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _StreakCard(streak: stats.streak)),
                    const SizedBox(width: 12),
                    Expanded(child: _FavoriteCard(category: stats.favoriteCategory)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _TotalCard(total: stats.totalDone),
            ],
          ),
        );
      },
    );
  }
}

// ---- الحسابات ----
class _Stats {
  _Stats(this.all);
  final List<TaskItem> all;

  List<DateTime> get weekDays => currentWeekDays();

  List<TaskItem> get weekTasks {
    final start = startOfWeek(DateTime.now());
    final end = DateTime(start.year, start.month, start.day + 7);
    return all.where((t) => !t.dueDate.isBefore(start) && t.dueDate.isBefore(end)).toList();
  }

  int get weekDone => weekTasks.where((t) => t.isCompleted).length;

  double get weekRate => weekTasks.isEmpty ? 0 : weekDone / weekTasks.length;

  /// نسبة الإنجاز لكل يوم (للرسم البياني)
  double rateFor(DateTime day) {
    final tasks = all.where((t) => isSameDay(t.dueDate, day)).toList();
    if (tasks.isEmpty) return 0;
    return tasks.where((t) => t.isCompleted).length / tasks.length;
  }

  /// أكثر تصنيف تهتم به
  TaskCategory? get favoriteCategory {
    if (all.isEmpty) return null;
    final counts = <TaskCategory, int>{};
    for (final t in all) {
      counts[t.category] = (counts[t.category] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// عدد الأيام المتتالية التي أُنجزت فيها مهمة واحدة على الأقل
  int get streak {
    final doneDays = all.where((t) => t.isCompleted).map((t) => dateOnly(t.dueDate)).toSet();
    var day = dateOnly(DateTime.now());
    // إذا لم تُنجز شيئاً اليوم بعد، نبدأ العد من أمس حتى لا تنكسر السلسلة صباحاً
    if (!doneDays.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (doneDays.contains(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  int get totalDone => all.where((t) => t.isCompleted).length;

  String get weekMessage {
    final r = weekRate;
    if (r >= 0.8) return 'أسبوع خرافي! أنتِ ملهمة 👑';
    if (r >= 0.5) return 'ماشية صح، كمّلي يا بطلة 💪';
    if (r >= 0.01) return 'كل خطوة صغيرة تفرق 🌱';
    return 'ابدئي اليوم بمهمة صغيرة 🌸';
  }
}

// ---- نسبة الإنجاز الأسبوعية ----
class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.stats});
  final _Stats stats;

  @override
  Widget build(BuildContext context) {
    final white90 = Colors.white.withValues(alpha: 0.9);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.pinkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.glow(),
      ),
      child: Row(
        children: [
          ProgressRing(progress: stats.weekRate, size: 88, lineWidth: 10, fontSize: 20),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('إنجاز هذا الأسبوع', style: AppTheme.font(15, weight: FontWeight.w500, color: white90)),
                const SizedBox(height: 4),
                Text(stats.weekMessage, style: AppTheme.font(17, weight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text(
                  '${arabicNumber(stats.weekDone)} من ${arabicNumber(stats.weekTasks.length)} مهام',
                  style: AppTheme.font(12.5, weight: FontWeight.w500, color: white90),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- رسم بسيط لأيام الأسبوع ----
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.stats});
  final _Stats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('أيام الأسبوع', style: AppTheme.headline.copyWith(color: AppColors.deepPink)),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final day in stats.weekDays)
                Expanded(child: _bar(day, stats.rateFor(day))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(DateTime day, double value) {
    final today = isToday(day);
    return Semantics(
      label: '${shortDayName(day)} ${arabicPercent(value)}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          children: [
            Container(
              height: 110,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(100),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: value),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (context, v, _) => Container(
                  height: (110 * v).clamp(8, 110).toDouble(),
                  decoration: BoxDecoration(
                    color: today ? AppColors.deepPink : AppColors.accent,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                shortDayName(day),
                style: AppTheme.font(
                  11,
                  weight: today ? FontWeight.w700 : FontWeight.w400,
                  color: today ? AppColors.deepPink : AppColors.secondaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- الأيام المتتالية ----
class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});
  final int streak;

  String get _message {
    if (streak == 0) return 'ابدئي سلسلتكِ اليوم';
    if (streak <= 2) return 'بداية حلوة!';
    if (streak <= 6) return 'مستمرة ومبدعة';
    return 'أسطورة الالتزام 👑';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShaderMask(
            shaderCallback: (rect) => const LinearGradient(
              colors: [AppColors.lightPink, AppColors.deepPink],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(rect),
            child: const Icon(Icons.local_fire_department_rounded, size: 30, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text('${arabicNumber(streak)} أيام',
              style: AppTheme.font(22, weight: FontWeight.w700, color: AppColors.deepPink)),
          Text('متتالية · $_message', style: AppTheme.caption),
        ],
      ),
    );
  }
}

// ---- التصنيف المفضل ----
class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.category});
  final TaskCategory? category;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(category?.emoji ?? '🌸', style: const TextStyle(fontSize: 28)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              category?.title ?? 'لا يوجد بعد',
              style: AppTheme.font(20, weight: FontWeight.w700, color: category?.color ?? AppColors.deepPink),
            ),
          ),
          Text('تصنيفكِ المفضل', style: AppTheme.caption),
        ],
      ),
    );
  }
}

// ---- المجموع + عبارة اليوم ----
class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total});
  final int total;

  /// عبارة تشجيعية تتغير كل يوم
  String get _dailyQuote {
    const quotes = [
      'أنتِ أقوى مما تتخيلين 💕',
      'النجاح مجموعة خطوات صغيرة تتكرر كل يوم 🌷',
      'اهتمي بنفسك، فأنتِ أهم مشروع عندك ✨',
      'لا بأس بالبطء، المهم ألا تتوقفي 🌸',
      'كل يوم فرصة جديدة لتلمعي 💖',
    ];
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays + 1;
    return quotes[dayOfYear % quotes.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('مجموع ما أنجزتِ', style: AppTheme.headline.copyWith(color: AppColors.deepPink)),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                child: Text(
                  arabicNumber(total),
                  key: ValueKey(total),
                  style: AppTheme.font(22, weight: FontWeight.w700, color: AppColors.deepPink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_dailyQuote, style: AppTheme.body.copyWith(color: AppColors.secondaryText)),
        ],
      ),
    );
  }
}
