// app_theme.dart
// ملف الهوية البصرية: الألوان، الخطوط، وشكل البطاقات (مطابق لـ Theme.swift)

import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  /// الخلفية الأساسية: وردي فاتح جداً
  static const background = Color(0xFFFFF5F7);

  /// لون البطاقات: أبيض ناصع
  static const card = Color(0xFFFFFFFF);

  /// وردي باستيل للأزرار والعناصر
  static const accent = Color(0xFFFFB6C1);

  /// وردي غامق للعناوين المهمة
  static const deepPink = Color(0xFFD81B60);

  /// وردي فاتح لبداية التدرج
  static const lightPink = Color(0xFFFF8DA1);

  /// لون النصوص الثانوية
  static const secondaryText = Color(0xFF9E7A86);

  /// لون النص الأساسي
  static const primaryText = Color(0xFF2B1A20);

  /// لافندر يُستخدم في قطع الاحتفال
  static const lavender = Color(0xFFB39DDB);

  /// ظل وردي خفيف جداً
  static Color get shadow => deepPink.withValues(alpha: 0.06);

  /// التدرج الوردي (بطاقة التقدم، الزر العائم، زر الحفظ)
  static const LinearGradient pinkGradient = LinearGradient(
    colors: [lightPink, deepPink],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

class AppTheme {
  AppTheme._();

  static const fontFamily = 'BalooBhaijaan2';
  static const double cornerRadius = 20;

  /// خط دائري بالحجم والوزن المطلوبين
  static TextStyle font(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.primaryText,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.35,
    );
  }

  // أحجام مقاربة لأحجام iOS
  static TextStyle get largeTitle => font(32, weight: FontWeight.w700, color: AppColors.deepPink);
  static TextStyle get title => font(22, weight: FontWeight.w700, color: AppColors.deepPink);
  static TextStyle get headline => font(17, weight: FontWeight.w600);
  static TextStyle get body => font(17);
  static TextStyle get subheadline => font(15, weight: FontWeight.w600, color: AppColors.secondaryText);
  static TextStyle get caption => font(12.5, weight: FontWeight.w500, color: AppColors.secondaryText);

  /// شكل البطاقة البيضاء (مثل .cardStyle() في iOS)
  static BoxDecoration cardDecoration({double radius = cornerRadius, Color color = AppColors.card}) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4)),
      ],
    );
  }

  /// ظل وردي أوضح للعناصر المميزة (بطاقة التقدم، الزر العائم)
  static List<BoxShadow> glow({double opacity = 0.25, double blur = 28, double y = 8}) {
    return [
      BoxShadow(
        color: AppColors.deepPink.withValues(alpha: opacity),
        blurRadius: blur,
        offset: Offset(0, y),
      ),
    ];
  }

  /// ثيم التطبيق الكامل
  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.deepPink,
      primary: AppColors.deepPink,
      surface: AppColors.background,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.deepPink,
        selectionHandleColor: AppColors.deepPink,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.deepPink
              : AppColors.accent.withValues(alpha: 0.45),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.background,
        headerBackgroundColor: AppColors.deepPink,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.deepPink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
