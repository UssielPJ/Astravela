# Project status

Last updated: 2026-12-22 (America/Mexico_City)

## Implemented

- Flutter 3.47.6 Android scaffold with provisional `com.astravela.astravela` namespace.
- Riverpod 3.5.0 controller/repository separation and go_router 18.2.1 navigation.
- Pure domain/provenance contracts and deterministic, credential-free fake repository.
- Immersive procedural home, segmented AstroScore, synchronized hourly chart/metrics, upcoming objects, quick actions and five tabs.
- Repository-backed event detail; honest preview pages for events, sky, maps, alerts, forecast and compass.
- Functional red mode and reduced-motion setting; loading/error/empty/offline components.
- Deny-by-default Firebase emulator files, minimal TypeScript Functions v2 health endpoint, CI and project documentation.

## Validation evidence

- `dart format --output=none --set-exit-if-changed .`: passed after formatting (15 files unchanged).
- `flutter analyze`: passed with no issues.
- `flutter test`: 7 tests passed.
- `flutter build apk --debug`: passed; APK is `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk` (189,671,207 bytes, SHA-256 `EBD8C482F0FD707D86EB87DABBCCF613DF86B925328681F7BFF9EF8385DE4A46`).
- `apkanalyzer`: package `com.astravela.astravela`, target API 36, minimum API 24, version `1.0.0+1`.
- Backend `npm run build`: passed; npm audit found 0 vulnerabilities. Local Node 26 produced the expected engine warning because Cloud runtime is pinned to Node 22.
- Installed and opened on the `Medium_Phone` Android AVD. Visual inspection found no visible overflow; logcat scan found no fatal exception or `RenderFlex overflowed`. Evidence: `apps/mobile/artifacts/screenshots/home.png`.
- Secret-pattern scan found no keys/private-key markers. Git has no remote and no commit/push/deployment was performed.

## Known limitations/blockers

- Astravela name, Android namespace, GitHub repository target and code license need owner confirmation.
- One Android AVD was inspected at its 1080×2400 device resolution; broader compact/tablet/text-scale/TalkBack QA remains pending.
- All user-facing values are DEMO fixtures, not current locality data.
- No Firebase project, production credentials, provider integration, astronomy engine, GPS, sensor, notification, map or 3D integration exists.
- IMO reuse, star catalog subset and VIIRS/map provider terms remain pending verification.

## Next recommended slice

Approve identity/name/package and license; then implement manual locality/timezone plus one cached weather adapter and validate a chosen offline astronomy engine against JPL Horizons reference fixtures. Do not remove DEMO labeling until those acceptance tests pass.
