# Plan 0001 — Foundation and first demo vertical

## Outcome

Create an Android-first Flutter demo for Astravela with an immersive, accessible home, deterministic demo data, real navigation, event detail, forecast interaction, red/reduced-motion modes, explicit non-production states, documentation, CI and local deny-by-default Firebase configuration.

## Acceptance criteria

- Real Flutter Android scaffold under `apps/mobile` and a five-tab shell.
- Home composition follows `IDENTIDAD_VISUAL.md`; all fixtures are visibly labelled demo.
- Hour selection changes metrics coherently; event CTA opens detail; preliminary destinations disclose their state.
- Loading, error, empty and offline presentations are testable.
- Unit/widget tests cover domain contracts, tabs, event detail, hour selection and display modes.
- Format, static analysis, tests and debug APK build are attempted and recorded honestly.

## Decisions

- Product name: Astravela, provisional from workspace name.
- Android application id: `com.astravela.astravela`, development-only pending owner confirmation.
- Flutter + Riverpod + go_router; no Firebase SDK or network package in demo startup.
- Procedural CustomPainter ambience avoids unlicensed media and supports reduced motion.
- Firebase is local configuration only, deny-by-default, with no deployment.

## Milestones

- [x] Inspect environment and visual identity.
- [x] Scaffold repository and app.
- [x] Implement domain/data/design/app shell/home/detail/previews.
- [x] Add documentation, Firebase configuration and CI.
- [x] Run validation and update status.

## Risks and open items

- No Android device is currently connected, so visual verification may be limited to tests/build unless an emulator is available.
- Final name, package namespace, GitHub destination and code license require owner approval.
- Current Firebase CLI requires JDK 25 for Java emulators; use Android Studio's bundled JDK, not the system Java 8 shim.

## Validation

- Flutter formatting check: passed, 15 Dart files unchanged after formatting.
- `flutter analyze`: passed, no issues.
- `flutter test`: 7 tests passed.
- `flutter build apk --debug`: passed using JDK 25 and an isolated Gradle cache capped at 8 workers.
- APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, target API 36, minimum API 24, package `com.astravela.astravela`.
- Backend `npm run build`: passed; `npm install` reported 0 vulnerabilities and warned that local Node 26 differs from the declared Cloud runtime Node 22.
- Installed and opened on `Medium_Phone`; real screenshot at `apps/mobile/artifacts/screenshots/home.png`. Logcat showed no fatal exception or RenderFlex overflow during inspection.
- Secret-pattern scan returned no matches. No remote, commit, Firebase deployment or GitHub repository was created.
