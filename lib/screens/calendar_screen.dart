// calendar_screen.dart
// تبويب التقويم: تقويم شهري بنقاط وردية تحت الأيام التي فيها مهام،
// وعند اختيار يوم تظهر مهامه في الأسفل مع زر لإضافة مهمة له

import 'package:material_ui/material_ui.dart';

import '../data/task_store.dart';
import '../models/task_item.dart';
import '../services/haptics.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_list.dart';
import 'add_task_sheet.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _store = TaskStore.instance;

  DateTime _displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();

  /// أيام الشهر المعروض، مع خانات فارغة قبل أول يوم ليتطابق مع عمود السبت
  List<DateTime?> get _monthDays {
    final first = _displayedMonth;
    final count = DateUtils.getDaysInMonth(first.year, first.month);
    final leadingBlanks = (first.weekday - DateTime.saturday + 7) % 7;
    return [
      ...List<DateTime?>.filled(leadingBlanks, null),
      for (var i = 0; i < count; i++) DateTime(first.year, first.month, i + 1),
    ];
  }

  void _select(DateTime day) {
    if (!isSameDay(day, _selectedDate)) Haptics.selection();
    setState(() => _selectedDate = day);
  }

  void _changeMonth(int step) {
    Haptics.selection();
    setState(() => _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + step));
  }

  void _goToToday() {
    final now = DateTime.now();
    setState(() {
      _displayedMonth = DateTime(now.year, now.month);
      _selectedDate = now;
    });
  }

  Future<void> _openAdd() async {
    final saved = await showAddTaskSheet(context, defaultDate: _selectedDate);
    if (saved != null && mounted) {
      setState(() {
        _selectedDate = saved;
        _displayedMonth = DateTime(saved.year, saved.month);
      });
    }
  }

  Future<void> _openEdit(TaskItem task) async {
    final saved = await showAddTaskSheet(context, task: task);
    if (saved != null && mounted) setState(() => _selectedDate = saved);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final dayTasks = _store.tasksOn(_selectedDate);
        final daysWithTasks = _store.all.map((t) => dateOnly(t.dueDate)).toSet();

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              Text('التقويم', style: AppTheme.largeTitle),
              const SizedBox(height: 16),
              _monthCard(daysWithTasks),
              const SizedBox(height: 16),

              // عنوان مهام اليوم المختار + زر الإضافة
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('مهام اليوم المختار', style: AppTheme.caption),
                        Text(formatFullDay(_selectedDate), style: AppTheme.title),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _openAdd,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.deepPink,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 4),
                          Text('إضافة', style: AppTheme.font(15, weight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (dayTasks.isEmpty)
                const EmptyStateView(message: 'يوم فاضي! اضغطي «إضافة» لتخطيط شيء جميل')
              else
                TaskList(tasks: dayTasks, onEdit: _openEdit),
            ],
          ),
        );
      },
    );
  }

  // ---- بطاقة الشهر ----
  Widget _monthCard(Set<DateTime> daysWithTasks) {
    final now = DateTime.now();
    final showTodayButton = _displayedMonth.year != now.year ||
        _displayedMonth.month != now.month ||
        !isToday(_selectedDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          // التنقل بين الشهور (في RTL: السهم الأيمن = الشهر السابق)
          Row(
            children: [
              _monthButton(Icons.chevron_right_rounded, 'الشهر السابق', -1),
              Expanded(
                child: Text(
                  formatMonthYear(_displayedMonth),
                  textAlign: TextAlign.center,
                  style: AppTheme.font(20, weight: FontWeight.w700, color: AppColors.deepPink),
                ),
              ),
              _monthButton(Icons.chevron_left_rounded, 'الشهر التالي', 1),
            ],
          ),
          const SizedBox(height: 14),

          // أسماء الأيام
          Row(
            children: [
              for (final name in weekdayHeaders)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(name, style: AppTheme.font(11, weight: FontWeight.w600, color: AppColors.secondaryText)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),

          // أيام الشهر
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: GridView(
              key: ValueKey(_displayedMonth),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                mainAxisExtent: 48,
              ),
              children: [
                for (final day in _monthDays)
                  day == null ? const SizedBox.shrink() : _dayCell(day, daysWithTasks),
              ],
            ),
          ),

          // زر العودة لليوم
          if (showTodayButton)
            TextButton(
              onPressed: _goToToday,
              child: Text('العودة إلى اليوم',
                  style: AppTheme.font(15, weight: FontWeight.w600, color: AppColors.deepPink)),
            ),
        ],
      ),
    );
  }

  Widget _monthButton(IconData icon, String label, int step) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => _changeMonth(step),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.accent.withValues(alpha: 0.25),
          ),
          child: Icon(icon, color: AppColors.deepPink),
        ),
      ),
    );
  }

  Widget _dayCell(DateTime day, Set<DateTime> daysWithTasks) {
    final selected = isSameDay(day, _selectedDate);
    final today = isToday(day);
    final hasTasks = daysWithTasks.contains(dateOnly(day));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _select(day),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.deepPink : Colors.transparent,
              border: Border.all(
                color: !selected && today ? AppColors.accent : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Text(
              arabicNumber(day.day),
              style: AppTheme.font(
                16,
                weight: selected || today ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? Colors.white
                    : (today ? AppColors.deepPink : AppColors.primaryText),
              ),
            ),
          ),
          const SizedBox(height: 3),
          // النقطة الوردية للأيام التي فيها مهام
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasTasks ? AppColors.deepPink : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}
