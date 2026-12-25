# Build and deployment

## Local mobile

```powershell
cd apps/mobile
flutter pub get
flutter run
flutter build apk --debug
```

The Android manifest declares Internet plus coarse/fine foreground location. It does not declare background location. No permission dialog or provider call occurs on first launch: location is requested only after **Usar mi ubicación**, while manual locality remains available. The selected locality and normalized forecast cache are stored with `shared_preferences` and can be cleared with application data.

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

The app is not wired to the emulators yet and checked-in rules deny all. Do not deploy, create a Firebase project, enable Blaze/Scheduler, upload signing keys or publish an APK without explicit approval.

## Cost controls

Current local demo cost is zero. Before production: model reads/writes/function invocations/egress/provider calls; cache reusable ingestion; set budget alerts (not a hard cap); approve commercial weather/map tiles; and load-test rules/queries in emulators.
