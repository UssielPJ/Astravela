# Astravela

Astravela is a provisional name for an Android-first pocket astronomical observatory. This repository currently contains Phase 0 foundations and a Phase 1 local demo vertical. Every value shown in the app is a deterministic fixture labelled **DEMO**; it is not current astronomical or weather information.

## Run the demo

Requirements verified on the founding environment: Flutter 3.47.6, Dart 3.13.5, Android SDK 36/build-tools 36.0.0 and the JDK 25 bundled with Android Studio.

```powershell
cd apps/mobile
flutter pub get
flutter run
```

Quality checks:

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

The app starts without an account, Firebase configuration, GPS permission or network traffic. Firebase files are an optional local deny-by-default scaffold only; see `docs/BUILD_DEPLOY.md`.

## Repository guide

- `apps/mobile`: Flutter app, feature-first code and tests.
- `backend/functions`: optional Cloud Functions v2 local health endpoint.
- `firebase`: Firestore/Storage rules and indexes.
- `docs`: product, architecture, data, science, design, privacy, testing and delivery.
- `.agent`: living plans for future Codex sessions.

Start with `AGENTS.md`, then `docs/PROJECT_STATUS.md`. The final product name, Android namespace, GitHub repository and code license are intentionally not approved yet. Third-party data and media retain their own terms.

