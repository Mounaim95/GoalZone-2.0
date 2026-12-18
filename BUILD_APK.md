# بناء ملف APK

هذا السيرفر **ما فيهش Flutter SDK كامل + Android SDK**، لذلك ما نقدرش نخرج APK جاهز من هنا.
البناء خاصو يتدار على جهازك أو CI.

## المتطلبات
- Flutter 3.16+
- Android Studio / Android SDK
- JDK 17

## خطوات

```bash
# 1) فك الضغط
unzip GoalZone-Flutter-App.zip
cd goalzone

# 2) إنشاء مجلدات المنصات (مرة واحدة)
flutter create . --project-name goalzone --org com.goalzone

# 3) الاعتماديات
flutter pub get

# 4) (اختياري) Firebase
# flutterfire configure

# 5) مفتاح API في:
# lib/core/constants/app_constants.dart

# 6) بناء APK
flutter build apk --release

# الناتج:
# build/app/outputs/flutter-apk/app-release.apk
```

## App Bundle لمتجر Play
```bash
flutter build appbundle --release
```

## توقيع الإصدار
أنشئ keystore واملأ `android/key.properties` حسب توثيق Flutter الرسمي.
