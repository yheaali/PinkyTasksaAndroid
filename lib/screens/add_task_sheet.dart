// add_task_sheet.dart
// نافذة سفلية لإضافة مهمة جديدة أو تعديل مهمة موجودة (مثل AddTaskView.swift)

import 'package:material_ui/material_ui.dart';

import '../data/task_store.dart';
import '../models/task_item.dart';
import '../services/haptics.dart';
import '../theme/app_theme.dart';
import '../utils/arabic.dart';
import '../widgets/category_chip.dart';

/// يفتح النافذة ويرجع تاريخ المهمة المحفوظة (أو null لو أُغلقت بدون حفظ)
Future<DateTime?> showAddTaskSheet(
  BuildContext context, {
  TaskItem? task,
  DateTime? defaultDate,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => AddTaskSheet(task: task, defaultDate: defaultDate ?? DateTime.now()),
  );
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key, this.task, required this.defaultDate});

  /// المهمة التي نعدّلها (null = مهمة جديدة)
  final TaskItem? task;
  final DateTime defaultDate;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  late final TextEditingController _title;
  late TaskCategory _category;
  late DateTime _dueDate;
  final _focus = FocusNode();

  bool get _isEditing => widget.task != null;
  bool get _canSave => _title.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      // تعديل: نملأ الحقول من المهمة نفسها
      _title = TextEditingController(text: task.title);
      _category = task.category;
      _dueDate = task.dueDate;
    } else {
      // مهمة جديدة: التاريخ = اليوم المختار مع الساعة القادمة
      final nextHour = (DateTime.now().hour + 1).clamp(0, 23);
      final d = widget.defaultDate;
      _title = TextEditingController();
      _category = TaskCategory.selfCare;
      _dueDate = DateTime(d.year, d.month, d.day, nextHour);
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
    _title.addListener(() => setState(() {}));
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dueDate = DateTime(
            picked.year, picked.month, picked.day, _dueDate.hour, _dueDate.minute));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
    );
    if (picked != null) {
      setState(() => _dueDate = DateTime(
            _dueDate.year, _dueDate.month, _dueDate.day, picked.hour, picked.minute));
    }
  }

  /// حفظ المهمة ثم إغلاق النافذة
  Future<void> _save() async {
    if (!_canSave) return;
    final cleanTitle = _title.text.trim();
    final store = TaskStore.instance;

    final task = widget.task;
    if (task != null) {
      task
        ..title = cleanTitle
        ..category = _category
        ..dueDate = _dueDate;
      await store.update(task);
    } else {
      await store.add(TaskItem(title: cleanTitle, category: _category, dueDate: _dueDate));
    }
    Haptics.success();
    if (mounted) Navigator.of(context).pop(_dueDate);
  }

  Future<void> _delete() async {
    Haptics.light();
    await TaskStore.instance.delete(widget.task!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // العنوان وزر الإغلاق
            Row(
              children: [
                Expanded(
                  child: Text(_isEditing ? 'تعديل المهمة ✏️' : 'مهمة جديدة 🌷', style: AppTheme.title),
                ),
                Semantics(
                  button: true,
                  label: 'إغلاق',
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accent.withValues(alpha: 0.3),
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: AppColors.deepPink),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // 1) عنوان المهمة
            _section('عنوان المهمة', _titleField()),
            const SizedBox(height: 22),

            // 2) التصنيف
            _section(
              'التصنيف',
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 3.1,
                children: [
                  for (final item in TaskCategory.values)
                    CategoryChip(
                      category: item,
                      isSelected: item == _category,
                      onTap: () {
                        if (item != _category) Haptics.selection();
                        setState(() => _category = item);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 3) التاريخ والوقت
            _section(
              'الموعد',
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _dateRow(Icons.calendar_today_rounded, 'التاريخ', formatShortDate(_dueDate), _pickDate),
                    const Divider(height: 1, indent: 14, endIndent: 14, color: Color(0x14D81B60)),
                    _dateRow(Icons.access_time_rounded, 'الوقت', formatTime(_dueDate), _pickTime),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // 4) زر الحفظ
            _saveButton(),

            // زر الحذف يظهر في وضع التعديل فقط
            if (_isEditing) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.deepPink),
                  label: Text(
                    'حذف المهمة',
                    style: AppTheme.font(15, weight: FontWeight.w600, color: AppColors.deepPink),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _titleField() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _focus.hasFocus ? AppColors.accent : Colors.transparent, width: 2),
      ),
      child: TextField(
        controller: _title,
        focusNode: _focus,
        style: AppTheme.body,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _focus.unfocus(),
        decoration: InputDecoration(
          hintText: 'مثلاً: قراءة ١٠ صفحات',
          hintStyle: AppTheme.body.copyWith(color: AppColors.secondaryText.withValues(alpha: 0.6)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }

  Widget _dateRow(IconData icon, String label, String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.deepPink),
            const SizedBox(width: 10),
            Text(label, style: AppTheme.body),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(value, style: AppTheme.font(15, weight: FontWeight.w600, color: AppColors.deepPink)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _saveButton() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: _canSave ? 1 : 0.5,
      child: GestureDetector(
        onTap: _canSave ? _save : null,
        child: Container(
          width: double.infinity,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.lightPink, AppColors.deepPink]),
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppTheme.glow(opacity: 0.3, blur: 20, y: 5),
          ),
          child: Text(
            _isEditing ? 'حفظ التعديلات 💖' : 'حفظ المهمة 💖',
            style: AppTheme.font(17, weight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
    );
  }

  /// عنوان صغير فوق كل قسم
  Widget _section(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.subheadline),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}
