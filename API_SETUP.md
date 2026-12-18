# GoalZone 2.0 — Sports API setup

## Security change
The API-Sports key is now stored only on the backend. Do **not** put the provider key in Flutter `--dart-define` or commit it to GitHub. The APK calls the GoalZone backend instead.

## Run the backend in Termux (same Android phone)
```bash
cd ~/GoalZone-Original/goalzone/backend
cp .env.example .env
nano .env
# Set API_SPORTS_KEY to your real API-Sports key
chmod +x run.sh
./run.sh
```
Keep Termux running. Check `http://127.0.0.1:8000/health` in the phone browser.
The Android app's default backend address is `http://127.0.0.1:8000`.

## Build the APK
```bash
cd ~/GoalZone-Original/goalzone
flutter pub get
flutter build apk --release --dart-define=GOALZONE_BACKEND_URL=http://127.0.0.1:8000
```

## Production
Deploy `backend/` to a server with HTTPS, set `API_SPORTS_KEY` as a server environment secret, then build with:
```bash
flutter build apk --release --dart-define=GOALZONE_BACKEND_URL=https://YOUR_API_DOMAIN
```
Never ship a production APK with an HTTP endpoint. If you use a different local device or LAN server, use its reachable LAN IP instead of 127.0.0.1.

## API routes
- `GET /health`
- `GET /fixtures?live=all`
- `GET /fixtures?date=YYYY-MM-DD`
- `GET /standings?league=39&season=2026`
- `GET /fixtures/events?fixture=ID`
- `GET /fixtures/statistics?fixture=ID`
- `GET /fixtures/lineups?fixture=ID`
- `GET /fixtures/headtohead?h2h=TEAM1-TEAM2`
- `GET /players/topscorers?league=39&season=2026`

Provider plan limits still apply. Backend cache reduces duplicate calls but does not increase the provider quota.

## Firebase and payments
Firebase login, Firestore sync and push notifications remain disabled until you generate a real configuration with `flutterfire configure` and enable the required Firebase products. Payment URLs in the starter UI are placeholders: do not collect real donations until a payment backend and verified provider webhooks are implemented.
