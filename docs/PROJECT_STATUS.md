# Project status

Last updated: 2026-12-24 (America/Mexico_City)

## Current implemented capabilities

- Flutter 3.47.6 Android app with provisional `com.astravela.astravela` namespace, Riverpod and go_router. Five tabs, red mode, reduced motion and explicit loading/error/offline states remain intact.
- Existing manual Open-Meteo locality and cached 48-hour forecast remain available. **Usar mi ubicación** now performs one explicit foreground fix through Geolocator, distinguishing approximate/precise permission, denial/permanent denial, disabled service, timeout, stale and unavailable states. No request occurs at startup and no background permission/history exists.
- A GPS fix carries WGS84 latitude/longitude, nullable elevation, horizontal/vertical accuracy and measurement time. It is persisted only after the user confirms a valid bundled-database IANA timezone; GPS and the phone timezone are not treated as locality/timezone sources.
- Native Kotlin orientation uses Android's fused rotation vector with geomagnetic fallback, reports individual relevant hardware capabilities and emits the rear-camera `−Z` sight line plus a display-aware screen-top vector. Sensor use stops on toggle-off, background and route/controller disposal.
- Dart resolves magnetic azimuth, elevation and screen roll, applies dated/elevation-aware Android `GeomagneticField` declination exactly once, smooths unit vectors by spherical interpolation and exposes available/limited/interference/stale/unavailable quality without inventing angular precision.
- The functional Brújula shows a compass rose, estimated true or magnetic heading, elevation, quality, selected-object geometry, circular left/right delta, vertical delta, three-dimensional alignment and near-zenith/below-horizon states. Direct and near-solar guidance is blocked.
- Cielo retains manual pan/zoom and adds opt-in physical tracking with status/fallback, lateral roll and automatic return to manual control on gesture. Object/time context deep-links to `/brujula`; compatible star/planet/Moon selections expose **Localizar con brújula**.
- The offline `meeus-vsop87b-local-2` engine, 518-star BSC5P subset, local events/calendar, meteor reference extract, forecast, five tabs and Phase 5 planetarium remain intact.

## Reproducible evidence

- Before changes, `HEAD` and `origin/main` matched `cd78a02579a84d62f49296f5fb578b8db91352a3`; the existing suite passed 48 tests.
- `geolocator 14.2.0` is compatible with the installed Flutter 3.47.6/Dart 3.13.5. Android declares coarse/fine foreground permissions only; package inspection found no background location permission.
- `dart format --output=none --set-exit-if-changed .` passed with 62 files unchanged; `flutter analyze` passed with no issues; the complete suite passed 59 tests.
- New deterministic tests cover explicit permission initiation/denial fallback, simulated stream cancellation, known Android rear-camera matrices, portrait/landscape screen-up roll, declination sign, circular wrap, vector slerp, old/unreliable samples, 3D separation, zenith/below-horizon behavior and solar blocking.
- Final `flutter build apk --debug` passed in 42.7 seconds. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 239,846,737 bytes, SHA-256 `143CEB5AF3FA3211F3969CD8CDB1FD0DBF65C04C2212A649AEE10EAB67BEDF08`.
- The final APK was installed on the 1080×2400 `Medium_Phone` AVD. Fresh launch showed no permission prompt. The explicit action displayed Android's precise/approximate foreground chooser; approximate one-time permission was confirmed by package state (`COARSE granted`, `FINE denied`). With Google Location Accuracy declined, the app produced its explicit 12-second timeout and retained manual search.
- Manual Monterrey selection recalculated forecast/astronomy. The AVD's synthetic rotation vector drove Brújula and Cielo true-north tracking; Júpiter correctly showed below-horizon state. Portrait and forced-landscape tracking rendered without a visible overflow. App-process logcat contained no fatal, Flutter, overflow or disposed-controller marker.
- Evidence under `apps/mobile/artifacts/screenshots/`: `phase6-home.png`, `phase6-location.png`, `phase6-permission.png`, `phase6-location-timeout.png`, `phase6-sky.png`, `phase6-tracking.png`, `phase6-landscape.png` and `phase6-compass.png`. No screenshot contains raw coordinates.
- Secret-pattern scan found no credential/private-key marker; `git ls-files` found no APK, keystore, `.env` or `google-services.json` tracked.

## Sources and scientific boundaries

- Android permission behavior follows the official location-permission guidance; approximate access must remain useful and may be substantially coarser than precise access.
- Android `SensorManager` supplies the fused absolute-orientation matrix in an east/magnetic-north/up world frame. Astravela points along rear-camera device `−Z`, not the phone's top edge. Display rotation remaps screen top for roll without changing the sight line.
- Android `GeomagneticField` returns east-positive magnetic declination for position, altitude and date. Its underlying model/version and freshness depend on the Android release; Astravela labels missing correction as magnetic rather than true north.
- The 5° alignment threshold and 15° solar exclusion are conservative interface rules, not measured sensor uncertainty or an eye-safety certification. The instrument is recreational/planning guidance, not telescope pointing.
- The star slice, stellar/planetary precision limitations, Open-Meteo provenance and DEMO AstroScore boundaries from Phase 5 remain unchanged.

## Known limitations

- No physical Android phone was connected. Emulator orientation/location are synthetic and do not validate real magnetometer accuracy, calibration, heading error, latency, motion stability, battery use or GPS time-to-fix. The reproducible phone protocol is in `docs/TESTING.md`.
- Android accuracy callbacks are categorical; the UI deliberately does not quote a heading uncertainty in degrees. Metal, cases, vehicles, buildings and local magnetic anomalies may degrade heading.
- Android controls the geomagnetic model; devices with old system images may use an aged model. A failed declination calculation falls back to explicitly magnetic north.
- GPS does not resolve locality or IANA timezone offline. Phase 6 requires manual IANA confirmation and uses a generic privacy-preserving device-location label.
- No AR/video camera, terrain horizon, atmospheric extinction, official constellation boundaries, deep-sky/satellite layer or catalog-object favorites exist. Meteor radiants are not wired as predictable individual meteor targets.
- Product name, Android namespace and code license remain provisional. Provider terms, tablet/2× text/full TalkBack and low-end physical-device profiling remain release gates.

## Delivery state

- Remote: `https://github.com/UssielPJ/Astravela.git`.
- Phase 5 remains published as `4b9aa70a0a5f553c2729b9967cc589ec3c0d5a7c`. Phase 6 passed its implementation, test, build, AVD, privacy, secret and artifact gates and its functional delivery was published as `c873cb25b347f0f55a4e20a1c2b843f0b39698c0`.
