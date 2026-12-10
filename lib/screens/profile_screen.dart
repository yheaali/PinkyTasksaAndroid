// profile_screen.dart
// تبويب حسابي: الاسم (يظهر في الترحيب)، تفعيل الاهتزازات والإشعارات

import 'package:material_ui/material_ui.dart';

import '../data/settings_store.dart';
import '../data/task_store.dart';
import '../services/haptics.dart';
import '../services/task_reminder.dart';
import '../theme/app_theme.dart';
import '../widgets/setting_toggle.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _settings = SettingsStore.instance;
  late final _nameController = TextEditingController(text: _settings.userName);
  bool _permissionDenied = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _setHaptics(bool on) {
    _settings.hapticsEnabled = on;
    Haptics.selection();
  }

  /// عند تفعيل الإشعارات: نطلب الإذن ثم نجدول تذكيرات المهام القادمة
  Future<void> _setNotifications(bool on) async {
    Haptics.selection();
    if (!on) {
      _settings.notificationsEnabled = false;
      await TaskReminder.cancelAll();
      return;
    }
    final granted = await TaskReminder.requestPermission();
    if (!mounted) return;
    setState(() => _permissionDenied = !granted);
    _settings.notificationsEnabled = granted;
    if (granted) {
      for (final task in TaskStore.instance.all) {
        await TaskReminder.schedule(task);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        final name = _settings.trimmedName;

        return SafeArea(
          bottom: false,
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _Avatar(name: name),
                const SizedBox(height: 18),

                // الاسم
                _card('اسمكِ', [
                  TextField(
                    controller: _nameController,
                    style: AppTheme.body,
                    textInputAction: TextInputAction.done,
                    onChanged: (v) => _settings.userName = v,
                    decoration: InputDecoration(
                      hintText: 'اكتبي اسمكِ هنا',
                      hintStyle: AppTheme.body.copyWith(color: AppColors.secondaryText.withValues(alpha: 0.6)),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  Text(
                    'سيظهر في رسالة الترحيب: أهلاً يا ${name.isEmpty ? '...' : name} ✨',
                    style: AppTheme.caption,
                  ),
                ]),
                const SizedBox(height: 18),

                // الإعدادات
                _card('الإعدادات', [
                  SettingToggle(
                    icon: Icons.vibration_rounded,
                    title: 'الاهتزازات',
                    subtitle: 'اهتزاز خفيف عند الإنجاز والإضافة',
                    value: _settings.hapticsEnabled,
                    onChanged: _setHaptics,
                  ),
                  const Divider(height: 1, color: Color(0x14D81B60)),
                  SettingToggle(
                    icon: Icons.notifications_active_rounded,
                    title: 'الإشعارات',
                    subtitle: 'تذكير لطيف في وقت كل مهمة',
                    value: _settings.notificationsEnabled,
                    onChanged: _setNotifications,
                  ),
                  if (_permissionDenied)
                    Text(
                      'الإشعارات مقفلة من إعدادات الجهاز. فعّليها من الإعدادات ← التطبيقات ← PinkyTasks ← الإشعارات.',
                      style: AppTheme.caption.copyWith(color: AppColors.deepPink),
                    ),
                ]),
                const SizedBox(height: 18),

                // عن التطبيق
                _card('عن التطبيق', [
                  Row(
                    children: [
                      Expanded(
                        child: Text('PinkyTasks', style: AppTheme.headline.copyWith(color: AppColors.deepPink)),
                      ),
                      Text('الإصدار ١٫٠', style: AppTheme.caption),
                    ],
                  ),
                  Text('صُنع بحب لتنظيم يومكِ بلطف 💕',
                      style: AppTheme.body.copyWith(color: AppColors.secondaryText)),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }

  /// بطاقة بيضاء بعنوان صغير
  Widget _card(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTheme.subheadline),
          for (final child in children) ...[const SizedBox(height: 12), child],
        ],
      ),
    );
  }
}

/// صورة رمزية بالحرف الأول من الاسم
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '' : name.characters.first;
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.lightPink, AppColors.deepPink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: AppTheme.glow(opacity: 0.3),
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
            child: initial.isEmpty
                ? const Icon(Icons.person_rounded, key: ValueKey(''), size: 44, color: Colors.white)
                : Text(
                    initial,
                    key: ValueKey(initial),
                    style: AppTheme.font(36, weight: FontWeight.w700, color: Colors.white),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Text(name.isEmpty ? 'مرحباً يا جميلة' : 'أهلاً يا $name', style: AppTheme.title),
      ],
    );
  }
}
