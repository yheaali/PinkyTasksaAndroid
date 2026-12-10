// task_item.dart
// نموذج بيانات المهمة + التصنيفات (مطابق لـ TaskItem.swift)

import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// تصنيفات المهام: كل تصنيف له اسم عربي، إيموجي، أيقونة، ولون خاص
enum TaskCategory {
  selfCare('عناية بالنفس', '🧖‍♀️', Icons.auto_awesome, Color(0xFFEC407A)),
  study('دراسة', '📚', Icons.menu_book_rounded, Color(0xFF7E57C2)),
  shopping('تسوق', '🛍️', Icons.shopping_bag_rounded, Color(0xFFEF6C00)),
  goals('أهدافي', '💖', Icons.favorite_rounded, Color(0xFFD81B60));

  const TaskCategory(this.title, this.emoji, this.icon, this.color);

  final String title;
  final String emoji;
  final IconData icon;
  final Color color;

  /// لو كانت المهمة محفوظة بتصنيف غير معروف تظهر تحت "أهدافي"
  static TaskCategory fromName(String? name) {
    return TaskCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => TaskCategory.goals,
    );
  }
}

/// المهمة الواحدة
class TaskItem {
  TaskItem({
    String? id,
    required this.title,
    this.category = TaskCategory.selfCare,
    DateTime? dueDate,
    this.isCompleted = false,
    DateTime? createdAt,
  })  : id = id ?? _newId(),
        dueDate = dueDate ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String title;
  TaskCategory category;
  DateTime dueDate;
  bool isCompleted;
  final DateTime createdAt;

  /// رقم ثابت للإشعار مشتق من معرّف المهمة
  int get notificationId {
    // FNV-1a: يعطي نفس الرقم دائماً لنفس النص
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF;
  }

  // ---- التحويل من/إلى JSON للحفظ المحلي ----

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String?,
        title: json['title'] as String? ?? '',
        category: TaskCategory.fromName(json['category'] as String?),
        dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
        isCompleted: json['isCompleted'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      );

  static final _random = Random();

  static String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
}
