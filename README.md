# GoalZone 2.0 🏆

تطبيق رياضي متعدد الرياضات — مباريات ونتائج، ترتيب، أخبار، مفضلة، إشعارات، بودكاست ومساعد داخل التطبيق.

## Stack
- Flutter / Dart mobile client
- Provider state management
- Dio HTTP client
- Hive cache + SQLite local analytics
- Firebase integration (requires your own Firebase project)
- FastAPI backend proxy + HTTPX
- API-Sports provider integration

## Important
API credentials are stored on the backend, never in the APK. See `API_SETUP.md` for Termux and production setup.

## Build
```bash
flutter pub get
flutter test
flutter build apk --release --dart-define=GOALZONE_BACKEND_URL=http://127.0.0.1:8000
```

## Project status
This archive is an upgraded development baseline, not a claim that all third-party services are configured. Firebase, API-Sports, payment providers, and production hosting each require their own credentials and verification. Demo data is used as a fallback when the sports backend is unavailable.
