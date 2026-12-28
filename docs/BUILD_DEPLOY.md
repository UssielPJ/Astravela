# Build and deployment

## Local mobile

```powershell
cd apps/mobile
flutter pub get
flutter run
flutter build apk --debug
```

The Android manifest declares Internet, coarse/fine foreground location, notification, vibration and reboot restore. It declares neither background location nor exact-alarm permission. No permission dialog or provider call occurs on first launch: location is requested only after **Usar mi ubicación**, and notification permission only after an explicit reminder/test action. Local reminders use inexact alarms and may be delayed by Doze, battery policy or the device vendor.

The generated development namespace is `com.astravela.astravela`; rename it only after owner approval. Google Play requires new apps/updates to target Android 16/API 36 from 2026-08-31. Production signing, `flutter build appbundle`, Play listing and release tracks require separate secure credentials and explicit authorization. A debug APK is never a release artifact.

On the founding Windows machine, Flutter was pointed explicitly to the installed JDK with `flutter config --jdk-dir "C:\Program Files\Android\Android Studio1\jbr"`. A stale global Gradle cache referenced the former `Android Studio` path; the verified build used a temporary `GRADLE_USER_HOME` and `-Dorg.gradle.workers.max=8`. These paths are machine-specific and are not committed.

## Local backend/emulators

Firebase CLI 15.32.1 now requires Node 22+ and JDK 25+ for Java emulators. The system Java shim is Java 8, so set `JAVA_HOME` to Android Studio's bundled JDK 25 for the terminal session. Then:

```powershell
cd backend/functions
npm ci
npm run build
cd ../..
firebase emulators:start --project astravela-demo-local
```

The app is not wired to the emulators. Firestore rules expose only public normalized reads, owner-scoped private records and server-only jobs; their authorization tests run against the local emulator. Do not deploy, create a Firebase project, enable Blaze/Scheduler, upload signing keys or publish an APK without explicit approval.

The mobile build includes optional Firebase Core/Messaging adapters but has no `google-services.json`, does not initialize Firebase and does not request a token. Real remote delivery requires an owner-authorized project, generated platform configuration kept outside source control, FlutterFire setup, authentication, App Check, token revocation/rotation, Secret Manager sender credentials, retention policy, budgets and physical-device send/open tests. The current backend exports only `health`; the notification processor and mock sender are testable code, not a deployed scheduled function.

## Cost controls

Current local demo cost is zero. Before production: model reads/writes/function invocations/egress/provider calls; cache reusable ingestion; set budget alerts (not a hard cap); approve commercial weather/map tiles; and load-test rules/queries in emulators.

## Phase 8 map assets

The build packages MapLibre native libraries and `assets/maps`. Regenerate the bounded assets intentionally from the repository root with `dart run tool/import_phase8_map_assets.dart`. The importer makes 300 paced polygon requests and must not become a runtime service or unbounded global scrape. Verify terms, source year, sizes and SHA-256 values in `docs/DATA_SOURCES.md`. Do not add public OSM tile downloads, a global VNL GeoTIFF, APKs or private saved-place storage to Git.
