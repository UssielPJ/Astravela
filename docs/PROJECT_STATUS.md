# Project status

Last updated: 2026-12-23 (America/Mexico_City)

## Current implemented capabilities

- Flutter 3.47.6 Android app with provisional `com.astravela.astravela` namespace, Riverpod 3.5.0 and go_router 18.2.1. The cinematic Home, five-tab navigation, red mode, reduced motion and explicit loading/error/empty/offline states remain intact.
- Explicit manual Open-Meteo locality selection with WGS84 coordinates, optional elevation and IANA timezone. The selection and one typed 48-hour forecast persist locally; no GPS permission, account or telemetry is used.
- Offline `meeus-vsop87b-local-2` astronomy engine for the Sun, Moon and Mercury through Neptune: topocentric apparent-of-date coordinates, true-north horizontal coordinates, distance, optional labelled refraction, rise/set/transit, twilight, lunar illumination and observation windows.
- Local-first event calendar for principal lunar phases and equinoxes/solstices. Immutable events carry stable identity, provenance, precision, uncertainty, status, scope and optional local relevance.
- Persistent bounded event cache, interval queries, provider merge/deduplication/update/cancellation behavior and local favorites.
- Functional Events search, filters, chronological and monthly views, repository-backed detail and a calculated Home hero. Global occurrence and local geometric visibility are kept separate.
- Notification-job and category-specific AstroScore profile contracts exist, but no OS notification is scheduled and AstroScore remains explicitly DEMO.

## Reproducible validation evidence

- `dart format --output=none --set-exit-if-changed .`: passed, 44 files unchanged.
- `flutter analyze`: passed with no issues.
- `flutter test`: 42 tests passed on the Phase 4 closure run.
- Frozen JPL Horizons API v1.3/DE441 matrix: 45 nine-body position/range fixtures across five sites. Equatorial error mean/max `0.00070°/0.00812°`; horizontal mean/max `0.00088°/0.00825°`; maximum distance relative error `0.00931%`.
- Frozen USNO API v4.0.1 references: all 49 principal lunar phases in 2027 pass with maximum sampled error 34.1 seconds; four seasonal instants pass within two minutes. Sydney, Quito and Tromsø one-day fixtures exercise southern seasons, date boundaries and polar absence; solar events pass within three minutes and lunar events within six minutes.
- `flutter build apk --debug`: passed. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 202,737,502 bytes, SHA-256 `8DC7BAA6283F134686349E1C6E0475ED575D4915853DCAF015E1533B46708593`.
- The APK was installed on the 1080×2400 `Medium_Phone` AVD. Home, Events list, monthly calendar and detail were inspected without visible overflow. With Wi-Fi and mobile data disabled, cached Home data and locally calculated event lists remained available.
- A compact 360×800 dp-equivalent configuration with text scale 1.3× was inspected; content wrapped/ellipsized without a Flutter overflow marker. The emulator was restored to its default display settings afterward.
- App-process logcat contained no fatal exception, Flutter error, `RenderFlex overflowed` or `Another exception was thrown` marker.
- Evidence: `phase4-home.png`, `phase4-events.png`, `phase4-calendar.png`, `phase4-detail.png`, `phase4-offline-events.png` and `phase4-compact-text.png` under `apps/mobile/artifacts/screenshots/`.

## Source and product boundaries

- Open-Meteo is the only runtime network provider. Its free endpoint is non-commercial/no-SLA; production plan, attribution placement and shared-cache topology still require product/legal approval.
- USNO and JPL Horizons are independent frozen validation references, not runtime dependencies.
- IMO permits attributed extracts under its published reuse policy. No IMO catalog has yet been included; a deliberately small, editioned meteor-shower subset is the next provider candidate.
- Event coverage is intentionally limited to lunar phases and seasons. Eclipse, meteor, satellite, occultation, aurora and planetary-event feeds are not simulated.
- Product name, Android namespace and code license remain provisional. The GitHub owner/repository are confirmed.

## Git and delivery state

- `origin` is `https://github.com/UssielPJ/Astravela.git`.
- Phases 0–3 are published at `35af8aa7ad67f4a6416469ea67eb44dd8f95beea`.
- Phase 4 has passed its closure gate and is ready for its dedicated commit/push.
- Secret-pattern and tracked-artifact audits found no credentials, private keys, signing material, `.env`, APK or AAB in Git.

## Known limitations

- Approximate Delta T, absent live Earth-orientation/polar-motion data, terrain horizon and real atmospheric state limit the engine to planning use. It is not approved for eclipse contacts, occultations or telescope pointing.
- Event weather context cannot extend beyond the loaded 48-hour forecast. Geometric visibility is not an observing guarantee.
- Compact 1.3× text and one 1080×2400 AVD were checked; tablet, 2× text, TalkBack traversal and physical low-end device profiling remain pending.
- Notification execution, sensor orientation, GPS, terrain, light-pollution maps, a licensed star catalog and a scientific planetarium are not yet implemented.

## Next recommended slice

Publish the validated Phase 4 commit. Then implement Phase 5 behind independent catalog, coordinate, projection, rendering and camera contracts: first approve a reproducible licensed bright-star subset and independent stellar-coordinate fixtures; then build an offline CustomPainter planetarium with manual camera/time controls, accessible object list and no physical sensors.
