# Phase 6 — ubicación automática, orientación física y brújula

## Outcome and acceptance criteria

Deliver an Android-first, privacy-explicit path that acquires device location only after the user taps **Usar mi ubicación**, confirms a valid IANA time zone, and can drive a functional compass and optional physical tracking in Cielo. Manual locality and all offline astronomy remain available. No background location, silent permission prompt, invented sensor precision, or unsafe solar guidance is allowed.

Done requires deterministic domain tests, widget/integration coverage with fake providers, format/analyze/test/build evidence, emulator inspection, a physical-device validation protocol when no phone is available, current documentation, secret/artifact review, and a coherent commit pushed to `origin/main`.

## Observed baseline

- On 2026-12-24, `HEAD` and `origin/main` matched at `cd78a02579a84d62f49296f5fb578b8db91352a3` after `git fetch origin`.
- The complete Flutter suite passed 48 tests before Phase 6 changes.
- Android currently declares only `INTERNET`; `MainActivity` is an empty `FlutterActivity`.
- Locality is explicit and persisted through `LocationRepository`; `ObserverLocation` already supports nullable elevation and horizontal accuracy.
- Cielo already has an engine-neutral `ExternalOrientationSource` contract, manual camera controls, typed object/time deep links, and deterministic horizontal object snapshots.
- `/brujula` still resolves to an honest preview screen.

## Decisions and rationale

- Add `geolocator` as the sole location dependency. It exposes Android service, permission, precision and one-shot fixes while keeping authorization behind an explicit user gesture.
- Declare coarse and fine foreground permissions only. Approximate fixes remain usable and visibly labeled; background permission is out of scope.
- GPS coordinates do not imply an IANA identifier. Automatic location therefore requires an explicit, validated time-zone confirmation, prefilled from the already selected locality when available; device time zone is never silently treated as physical location.
- Implement orientation natively with Android `SensorManager` and `GeomagneticField`, exposed through Flutter channels. This avoids stacking sensor plugins and keeps sensor availability, timestamps and Android accuracy values intact.
- The rear-camera sight line is device `-Z`. Native rotation vectors map it into Android's east/north/up world frame; Dart owns filtering, true-north correction, quality interpretation and target guidance.
- Apply magnetic declination exactly once: `true bearing = magnetic bearing + east-positive declination`. Geomagnetic model/version and age limitations remain visible in documentation.
- Share one lifecycle-aware orientation controller between Compass and Cielo. Manual Cielo interaction disables tracking immediately.
- Never guide toward the Sun. Targets within a conservative angular exclusion zone around it also suppress directional guidance; this is a UI safety guard, not a certified eye-safety boundary.

## Milestones

1. **Contracts and platform boundary — complete.** Automatic-location result types, matrix/vector orientation models, native channels, foreground permissions and capability reporting are implemented.
2. **Explicit locality flow — complete.** User gesture, permission/service/timeout/permanent-denial/stale handling, approximate/precise labels, IANA confirmation and persistence are implemented.
3. **Orientation application layer — complete.** Sight/screen vectors, slerp, declination, roll, staleness, quality, simulator and lifecycle ownership are implemented.
4. **Compass and guidance — complete.** North reference, target deltas, zenith behavior, solar exclusion, object/time links and textual fallbacks are implemented.
5. **Cielo integration — complete.** Physical-tracking toggle/status, roll, lifecycle suspension, gesture fallback and object-to-compass action are implemented.
6. **Evidence and delivery — in progress.** Tests, final APK, emulator flows, screenshots, documentation and audits passed; commit/push remain.

## Risks and mitigations

- Emulator sensor data may be absent or synthetic: keep a deterministic simulated source and publish a physical-device protocol without claiming real-device accuracy.
- Magnetic interference and Android accuracy callbacks are device-dependent: expose limited/uncalibrated/stale states and do not manufacture degrees of accuracy.
- Display rotation and camera-axis sign errors are easy to introduce: test identity and known rotations with pure matrix/quaternion fixtures and document the `-Z` convention.
- Near zenith, azimuth becomes unstable: use three-dimensional angular separation and neutral movement language rather than left/right claims.
- Permission APIs can change: map every service/permission exception to an explicit recoverable state and never request on startup.
- `GeomagneticField` model freshness is controlled by Android: record the device-computed provenance and limitations rather than naming a guaranteed current WMM release.

## Validation commands and actual results

Run from `apps/mobile` unless noted:

- Baseline `flutter test`: **passed, 48 tests**.
- `dart format --output=none --set-exit-if-changed .`: **passed, 62 files unchanged**.
- `flutter analyze`: **passed, no issues**.
- `flutter test`: **passed, 59 tests**.
- `flutter build apk --debug`: **passed in 42.7 seconds**; 239,846,737 bytes; SHA-256 `143CEB5AF3FA3211F3969CD8CDB1FD0DBF65C04C2212A649AEE10EAB67BEDF08`.
- APK install/open and emulator flows: **passed on `Medium_Phone` AVD** for explicit approximate permission, timeout/manual fallback, compass, object link, physical tracking and landscape. Logcat scan was clean.
- Repository secret/generated-artifact audit: **passed**; no secret marker or tracked APK/keystore/private configuration.
- Functional delivery `c873cb25b347f0f55a4e20a1c2b843f0b39698c0` pushed to `origin/main`: **passed**. Final documentation commit and local/remote equality check remain.

## Unresolved questions

- Physical-device magnetic behavior cannot be accepted from an emulator; final evidence must state whether a real phone was available.
- Product name, Android namespace and code license remain provisional and are not changed by this phase.

## Next safe actions

Commit this delivery record, push it and verify exact local/remote equality. Physical-device validation remains the next separate QA action when hardware is available.
