# Study Planner

**Plan Every Study Session**

Flutter app for students: study planning, checklist, Pomodoro, schedule, progress tracking, and reminders.

## Features

- **Home** — Courses progress, premium banner, task filters (Yesterday / Today / Tomorrow / Next 7 days)
- **Schedule** — Weekly calendar with daily class timeline
- **Tasks** — Checklist with priorities, due dates, reminders
- **Pomodoro** — Focus timer with breaks (Pro: custom durations)
- **Progress** — Completion stats and charts (Pro)
- **Shop** — Earn or buy stars to unlock themes, backgrounds, skins, features
- **IAP** — 10 star packs (`sp_pack_1`–`sp_pack_10`) + remove ads (`sp_remove_ads`) via Google Play Billing

## App ID

- Android / iOS: `com.studyplannermng.studyplanner`

## Remote IAP config

- URL: https://api2.blwsmartware.net/R231.json
- `disable=1` → hides Google Billing popup; shop still works with earned stars

## Build

```bash
flutter pub get
dart run flutter_launcher_icons
flutter build appbundle --release
```

Signing: configure `android/key.properties` and `android/app/upload-keystore.jks`.

## Google Play products

See [iap_config/GOOGLE_PLAY_PRODUCTS.md](iap_config/GOOGLE_PLAY_PRODUCTS.md).
