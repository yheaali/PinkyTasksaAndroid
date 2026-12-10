// task_store.dart
// مخزن المهام: يحفظ كل المهام محلياً على الجهاز (بديل SwiftData)
// كل تغيير يُحفظ فوراً ويُبلّغ الشاشات لتتحدث

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_item.dart';
import '../services/task_reminder.dart';
import '../utils/arabic.dart';

class TaskStore extends ChangeNotifier {
  TaskStore._();
  static final TaskStore instance = TaskStore._();

  static const _kTasks = 'tasks_v1';

  late SharedPreferences _prefs;
  final List<TaskItem> _tasks = [];

  /// كل المهام مرتبة حسب الموعد
  List<TaskItem> get all {
    final list = List<TaskItem>.of(_tasks);
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  /// مهام يوم معيّن
  List<TaskItem> tasksOn(DateTime day) =>
      all.where((t) => isSameDay(t.dueDate, day)).toList();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_kTasks);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(decoded.map((e) => TaskItem.fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // ملف تالف؟ نبدأ من جديد بدل ما يتوقف التطبيق
      _tasks.clear();
    }
  }

  Future<void> _save() async {
    notifyListeners();
    await _prefs.setString(_kTasks, jsonEncode(_tasks.map((t) => t.toJson()).toList()));
  }

  /// إضافة مهمة جديدة + جدولة تذكيرها
  Future<void> add(TaskItem task) async {
    _tasks.add(task);
    await _save();
    TaskReminder.schedule(task);
  }

  /// حفظ تعديلات مهمة موجودة
  Future<void> update(TaskItem task) async {
    await _save();
    TaskReminder.schedule(task);
  }

  /// إنجاز / إلغاء إنجاز
  Future<void> toggle(TaskItem task) async {
    task.isCompleted = !task.isCompleted;
    await _save();
    // المهمة المنجزة لا تحتاج تذكيراً
    if (task.isCompleted) {
      TaskReminder.cancel(task);
    } else {
      TaskReminder.schedule(task);
    }
  }

  /// حذف المهمة مع إلغاء تذكيرها
  Future<void> delete(TaskItem task) async {
    _tasks.removeWhere((t) => t.id == task.id);
    TaskReminder.cancel(task);
    await _save();
  }
}
