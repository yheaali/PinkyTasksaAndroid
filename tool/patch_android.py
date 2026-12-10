#!/usr/bin/env python3
"""
يجهّز مجلد android/ بعد إنشائه تلقائياً بـ flutter create
(يُستخدم في GitHub Actions فقط لو رفعتِ المشروع بدون مجلد android/).

- يفعّل desugaring المطلوب لمكتبة الإشعارات
- يضيف أذونات ومستقبلات التذكيرات
- يضبط compileSdk على 37
- يسمّي التطبيق PinkyTasks
آمن للتشغيل أكثر من مرة: لا يكرر أي تعديل.
"""
import pathlib
import re

app = pathlib.Path("android/app")

# ---- build.gradle.kts ----
gradle = app / "build.gradle.kts"
s = gradle.read_text(encoding="utf-8")
if "isCoreLibraryDesugaringEnabled" not in s:
    s = s.replace("compileOptions {", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", 1)
if "desugar_jdk_libs" not in s:
    s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
# بعض المكتبات الحديثة تتطلب compileSdk 37 أو أحدث
s = re.sub(r"compileSdk\s*=\s*[^\n]+", "compileSdk = 37", s, count=1)
gradle.write_text(s, encoding="utf-8")

# ---- AndroidManifest.xml ----
manifest = app / "src/main/AndroidManifest.xml"
m = manifest.read_text(encoding="utf-8")
permissions = [
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.RECEIVE_BOOT_COMPLETED",
    "android.permission.SCHEDULE_EXACT_ALARM",
    "android.permission.VIBRATE",
]
for p in permissions:
    if p not in m:
        m = re.sub(r"(<manifest[^>]*>)", r'\1\n    <uses-permission android:name="%s"/>' % p, m, count=1)

if "ScheduledNotificationReceiver" not in m:
    receivers = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
    </application>"""
    m = m.replace("</application>", receivers, 1)

m = re.sub(r'android:label="[^"]*"', 'android:label="PinkyTasks"', m, count=1)
manifest.write_text(m, encoding="utf-8")
print("android/ patched for PinkyTasks ✔")
