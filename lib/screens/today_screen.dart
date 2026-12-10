// today_screen.dart
// شاشة اليوم: الترحيب، بطاقة التقدم، شريط الأسبوع، الفلاتر، وقائمة المهام

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/settings_store.dart';
import '../data/task_store.dart';
import '../models/task_item.dart';
import '../services/haptics.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/add_task_button.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/progress_card.dart';
import '../widgets/task_list.dart';
import '../widgets/week_strip.dart';
import 'add_task_sheet.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _store = TaskStore.instance;

  DateTime _selectedDate = DateTime.now();
  TaskFilter _filter = TaskFilter.all;
  bool _showCelebration = false;
  bool _wasAllDone = false;
  Timer? _celebrationTimer;

  @override
  void initState() {
    super.initState();
    _wasAllDone = _isAllDone(_store.tasksOn(_selectedDate));
    _store.addListener(_onTasksChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onTasksChanged);
    _celebrationTimer?.cancel();
    super.dispose();
  }

  bool _isAllDone(List<TaskItem> tasks) =>
      tasks.isNotEmpty && tasks.every((t) => t.isCompleted);

  /// تشغيل الاحتفال لما تصير النسبة ١٠٠٪
  void _onTasksChanged() {
    final allDone = _isAllDone(_store.tasksOn(_selectedDate));
    if (allDone && !_wasAllDone) _celebrate();
    _wasAllDone = allDone;
  }

  void _celebrate() {
    Haptics.celebrate();
    setState(() => _showCelebration = true);
    _celebrationTimer?.cancel();
    _celebrationTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted) setState(() => _showCelebration = false);
    });
  }

  void _selectDate(DateTime day) {
    setState(() {
      _selectedDate = day;
      // تغيير اليوم لا يُطلق الاحتفال
      _wasAllDone = _isAllDone(_store.tasksOn(day));
    });
  }

  Future<void> _openAddTask() async {
    final saved = await showAddTaskSheet(context, defaultDate: _selectedDate);
    if (saved != null && mounted) {
      _selectDate(saved);
      setState(() => _filter = TaskFilter.all);
    }
  }

  Future<void> _openEdit(TaskItem task) async {
    final saved = await showAddTaskSheet(context, task: task);
    if (saved != null && mounted) _selectDate(saved);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_store, SettingsStore.instance]),
      builder: (context, _) {
        final dayTasks = _store.tasksOn(_selectedDate);
        final done = dayTasks.where((t) => t.isCompleted).length;

        int count(TaskFilter f) => switch (f) {
              TaskFilter.all => dayTasks.length,
              TaskFilter.remaining => dayTasks.length - done,
              TaskFilter.done => done,
            };

        final visible = switch (_filter) {
          TaskFilter.all => dayTasks,
          TaskFilter.remaining => dayTasks.where((t) => !t.isCompleted).toList(),
          TaskFilter.done => dayTasks.where((t) => t.isCompleted).toList(),
        };

        return Stack(
          children: [
            SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 110), // مساحة للزر العائم
                children: [
                  const GreetingHeader(),
                  const SizedBox(height: 16),
                  ProgressCard(completed: done, total: dayTasks.length),
                  const SizedBox(height: 16),
                  WeekStrip(selectedDate: _selectedDate, onSelect: _selectDate),
                  const SizedBox(height: 16),
                  FilterChips(
                    selected: _filter,
                    count: count,
                    onSelect: (f) => setState(() => _filter = f),
                  ),
                  const SizedBox(height: 14),
                  if (visible.isEmpty)
                    const EmptyStateView()
                  else
                    TaskList(tasks: visible, onEdit: _openEdit),
                ],
              ),
            ),

            // الزر العائم: في اتجاه RTL يظهر في الزاوية اليسرى
            PositionedDirectional(
              end: 20,
              bottom: 16,
              child: AddTaskButton(onPressed: _openAddTask),
            ),

            // الاحتفال عند إكمال كل المهام
            if (_showCelebration) const Positioned.fill(child: CelebrationOverlay()),
          ],
        );
      },
    );
  }
}

/// الترويسة: ترحيب باسم المستخدمة
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final name = SettingsStore.instance.trimmedName;
    final greeting = name.isEmpty ? 'يا جميلة' : 'يا $name';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(formatFullDay(DateTime.now()), style: AppTheme.caption),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text('أهلاً $greeting ✨', style: AppTheme.largeTitle, maxLines: 1),
        ),
      ],
    );
  }
}
