// اختبارات بسيطة للأدوات المساعدة (تشتغل في GitHub Actions قبل البناء)

import 'package:flutter_test/flutter_test.dart';
import 'package:pinky_tasks/models/task_item.dart';
import 'package:pinky_tasks/utils/arabic.dart';

void main() {
  test('الأرقام العربية', () {
    expect(arabicNumber(2026), '٢٠٢٦');
    expect(arabicPercent(0.6), '٪٦٠');
  });

  test('الأسبوع يبدأ من السبت', () {
    // الخميس 10 ديسمبر 2026 ← السبت 5 ديسمبر
    final start = startOfWeek(DateTime(2026, 12, 10, 15));
    expect(start, DateTime(2026, 12, 5));
    expect(start.weekday, DateTime.saturday);
  });

  test('حفظ واسترجاع المهمة', () {
    final task = TaskItem(title: 'مراجعة درس الأحياء', category: TaskCategory.study);
    final copy = TaskItem.fromJson(task.toJson());
    expect(copy.id, task.id);
    expect(copy.title, task.title);
    expect(copy.category, TaskCategory.study);
    expect(copy.notificationId, task.notificationId);
    expect(TaskCategory.fromName('work'), TaskCategory.goals);
  });
}
