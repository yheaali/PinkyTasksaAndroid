// settings_store.dart
// إعدادات المستخدمة: الاسم، الاهتزازات، الإشعارات (مثل @AppStorage في iOS)

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore._();
  static final SettingsStore instance = SettingsStore._();

  static const _kName = 'userName';
  static const _kHaptics = 'hapticsEnabled';
  static const _kNotifications = 'notificationsEnabled';

  late SharedPreferences _prefs;

  String _userName = '';
  bool _hapticsEnabled = true;
  bool _notificationsEnabled = false;

  String get userName => _userName;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get notificationsEnabled => _notificationsEnabled;

  /// الاسم بدون مسافات زائدة
  String get trimmedName => _userName.trim();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _userName = _prefs.getString(_kName) ?? '';
    _hapticsEnabled = _prefs.getBool(_kHaptics) ?? true;
    _notificationsEnabled = _prefs.getBool(_kNotifications) ?? false;
  }

  set userName(String value) {
    _userName = value;
    _prefs.setString(_kName, value);
    notifyListeners();
  }

  set hapticsEnabled(bool value) {
    _hapticsEnabled = value;
    _prefs.setBool(_kHaptics, value);
    notifyListeners();
  }

  set notificationsEnabled(bool value) {
    _notificationsEnabled = value;
    _prefs.setBool(_kNotifications, value);
    notifyListeners();
  }
}
