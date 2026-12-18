# تجهيز GoalZone للنشر

## قبل البناء

1. **Firebase**
   - نفّذ `flutterfire configure`
   - ضع `google-services.json` (Android) و `GoogleService-Info.plist` (iOS)
   - فعّل Auth + Firestore + Cloud Messaging
   - انشر `firestore.rules`

2. **API Keys**
   - ضع مفتاح API-Football في `lib/core/constants/app_constants.dart`

3. **الأيقونة والشاشة الافتتاحية**
   ```bash
   flutter pub add flutter_launcher_icons
   # عدّل pubspec ثم:
   flutter pub run flutter_launcher_icons
   ```

4. **اسم الحزمة**
   - Android: `applicationId` في `android/app/build.gradle`
   - iOS: Bundle Identifier في Xcode

## البناء

### Android (AAB لمتجر)
```bash
flutter build appbundle --release
# الناتج: build/app/outputs/bundle/release/app-release.aab
```

### Android (APK للاختبار)
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ipa --release
# يحتاج Mac + Apple Developer Account
```

## متجر Google Play
1. حساب Google Play Console
2. إنشاء تطبيق → رفع AAB
3. سياسة الخصوصية (رابط مطلوب)
4. لقطات شاشة + وصف بالعربية/الإنجليزية

## App Store
1. Apple Developer Program
2. App Store Connect
3. Privacy Nutrition Labels
4. TestFlight للاختبار

## اختبار سريع محلي
```bash
cd goalzone
flutter pub get
flutter run
```
(بدون مفاتيح Firebase/API يعمل بوضع Demo)
