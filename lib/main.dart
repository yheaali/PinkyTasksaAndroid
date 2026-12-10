// main.dart
// نقطة بداية التطبيق (مثل PinkyTasksApp.swift)

import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'data/settings_store.dart';
import 'data/task_store.dart';
import 'screens/home_shell.dart';
import 'services/task_reminder.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تحميل البيانات المحفوظة وتجهيز التواريخ العربية والإشعارات
  await initializeDateFormatting('ar');
  await SettingsStore.instance.load();
  await TaskStore.instance.load();
  await TaskReminder.init();

  // شريط الحالة شفاف بأيقونات داكنة ليتناسق مع الخلفية الوردية الفاتحة
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(const PinkyTasksApp());
}

class PinkyTasksApp extends StatelessWidget {
  const PinkyTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PinkyTasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // الواجهة بالعربية ومن اليمين لليسار
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeShell(),
    );
  }
}
