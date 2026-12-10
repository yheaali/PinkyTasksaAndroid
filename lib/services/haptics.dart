// haptics.dart
// الاهتزازات: تحترم إعداد المستخدمة في شاشة حسابي

import 'package:flutter/services.dart';

import '../data/settings_store.dart';

class Haptics {
  Haptics._();

  static bool get _enabled => SettingsStore.instance.hapticsEnabled;

  /// اختيار يوم / فلتر / تبويب
  static void selection() {
    if (_enabled) HapticFeedback.selectionClick();
  }

  /// نجاح: إنجاز مهمة أو إضافة مهمة
  static Future<void> success() async {
    if (!_enabled) return;
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }

  /// لمسة خفيفة (إلغاء الإنجاز)
  static void light() {
    if (_enabled) HapticFeedback.lightImpact();
  }

  /// لمسة متوسطة (الزر العائم)
  static void medium() {
    if (_enabled) HapticFeedback.mediumImpact();
  }

  /// احتفال بإنجاز كل مهام اليوم
  static Future<void> celebrate() async {
    if (!_enabled) return;
    for (var i = 0; i < 3; i++) {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  }
}
