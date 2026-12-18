# إعداد Firebase لمشروع GoalZone

## 1. إنشاء مشروع Firebase

1. اذهب إلى [Firebase Console](https://console.firebase.google.com)
2. اضغط **Add project** → سمّه `goalzone-app`
3. عطّل Google Analytics (اختياري) → Create project

## 2. إضافة التطبيقات

### Android
1. Add app → Android
2. Package name: `com.goalzone.app`
3. حمّل `google-services.json` وضعه في `android/app/`

### iOS
1. Add app → iOS
2. Bundle ID: `com.goalzone.app`
3. حمّل `GoogleService-Info.plist` وضعه في `ios/Runner/`

## 3. تفعيل الخدمات

### Authentication
- Authentication → Sign-in method
- فعّل: **Email/Password**
- فعّل: **Google**
- فعّل: **Apple** (لـ iOS)

### Firestore Database
- Build → Firestore Database → Create database
- ابدأ في **Production mode**
- اختر أقرب منطقة (europe-west مثلاً)

### Cloud Messaging
- يتم تفعيله تلقائياً مع Firebase

### Storage (اختياري)
- للصور الشخصية والأخبار

## 4. ربط Flutter

```bash
# تثبيت FlutterFire CLI
dart pub global activate flutterfire_cli

# تسجيل الدخول
firebase login

# إعداد المشروع
flutterfire configure
```

هذا الأمر سيحدّث ملف `lib/firebase/firebase_options.dart` تلقائياً.

## 5. هيكل قاعدة البيانات (Firestore)

```
firestore/
├── users/{uid}
│   ├── name: string
│   ├── email: string
│   ├── photoUrl: string?
│   ├── favoriteTeams: string[]
│   ├── favoriteLeagues: string[]
│   ├── favoriteMatches: string[]
│   ├── notificationSettings: map
│   ├── fcmTokens: string[]
│   ├── createdAt: timestamp
│   └── lastLogin: timestamp
│
├── news/{newsId}
│   ├── title: string
│   ├── description: string?
│   ├── content: string?
│   ├── imageUrl: string?
│   ├── category: string
│   ├── source: string?
│   ├── author: string?
│   ├── publishedAt: timestamp
│   └── url: string?
│
└── admin/
    └── config
        ├── maintenanceMode: bool
        └── minAppVersion: string
```

## 6. قواعد الأمان (Security Rules)

انسخ القواعد من ملف `firestore.rules`
