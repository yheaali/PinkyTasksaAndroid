// task_reminder.dart
// تذكيرات المهام (إشعارات محلية في وقت كل مهمة)

import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/settings_store.dart';
import '../models/task_item.dart';

class TaskReminder {
  TaskReminder._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_reminders',
      'تذكير المهام',
      channelDescription: 'تذكير لطيف في وقت كل مهمة',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFFD81B60),
    ),
  );

  /// تجهيز الإشعارات والمنطقة الزمنية (مرة واحدة عند تشغيل التطبيق)
  static Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('Timezone fallback: $e'); // نكمل بالمنطقة الافتراضية
    }
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifications init failed: $e');
    }
  }

  /// طلب إذن الإشعارات من المستخدمة (Android 13+)
  static Future<bool> requestPermission() async {
    if (!_ready) return false;
    final granted = await _android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// جدولة تذكير في وقت المهمة (فقط إذا كانت الإشعارات مفعّلة والمهمة لم تُنجز بعد)
  static Future<void> schedule(TaskItem task) async {
    if (!_ready) return;
    await cancel(task);
    if (!SettingsStore.instance.notificationsEnabled ||
        task.isCompleted ||
        !task.dueDate.isAfter(DateTime.now())) {
      return;
    }

    // التوقيت الدقيق يحتاج إذناً خاصاً في بعض الأجهزة، وإلا نستخدم توقيتاً تقريبياً
    final exact = await _android?.canScheduleExactNotifications() ?? false;

    try {
      await _plugin.zonedSchedule(
        id: task.notificationId,
        title: 'تذكير لطيف 🌸',
        body: '${task.category.emoji} ${task.title}',
        scheduledDate: tz.TZDateTime.from(task.dueDate, tz.local),
        notificationDetails: _details,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Schedule failed: $e');
    }
  }

  static Future<void> cancel(TaskItem task) async {
    if (!_ready) return;
    await _plugin.cancel(id: task.notificationId);
  }

  static Future<void> cancelAll() async {
    if (!_ready) return;
    await _plugin.cancelAll();
  }
}
