# Project status — Phase 10

Last updated: 2026-12-29 (America/Mexico_City)

## Current implementation

- NASA explicitly loads three independent scientific providers; opening the app or NASA tab initiates no provider request. Partial failures preserve successful sections. Existing Phase 1–9 functionality remains intact.
- NASA Science APOD Basic: current publication, original English, credits/copyright, image/video/other distinction, paginated archive, zoomable image detail and source link. Metadata persists six hours; image bytes use a device cache.
- CelesTrak NORAD 25544 CSV/OMM persists two hours, including manual-refresh reuse. Local `satellite_observer 1.0.1` SGP4 supplies timestamped estimated position, altitude, inertial speed, trajectory and selected-locality passes. MapLibre uses bundled Natural Earth world geometry. UTC calculations and IANA presentation remain separate; no observer coordinates reach CelesTrak.
- ISS elements older than three days are refused; pass search is clipped to this boundary. Potential visibility distinguishes civil darkness/spacecraft illumination from geometric crossing. No ISS alerts were added.
- JPL CAD v1.5: typed NEO list/detail, nominal/min/max distance, km/LD, relative speed, nullable diameter/uncertainty, TDB timestamps and source/update context. No impact-risk or apparent-visibility inference.
- Eight-second timeouts, persistent caches, stale fallback, explicit errors and coordinator deduplication. JPL requests are serialized. ADR 0012 evaluates future shared backend caching without activating infrastructure.

## Phase 10 validation evidence

- Clean baseline Phase 9 local/remote commit: `f2a58e77a3b2b2596b29998108d2751b03f20077`; baseline 90 tests passed.
- Full Flutter suite: 105 tests passed. Added adapter/cache/partial-failure/no-startup-request tests, independent ISS TEME/subpoint/pass fixtures, stale refusal, NEO schema/interval/unit checks and APOD navigation at 2x text.
- `flutter analyze`: no issues. NASA analysis also passed after terrestrial-context changes.
- `dart format --output=none --set-exit-if-changed lib test tool`: passed, 91 files unchanged. The `.` variant encounters an inaccessible generated Gradle path on Windows; source directories are verified explicitly.
- Backend: five tests passed. Firestore Emulator: four tests passed using JDK 25 on PATH. No rules changed or services deployed.
- Final `flutter build apk --debug`: passed in 50.9 seconds. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 260972273 bytes, SHA-256 `0FBE808F1994621086D05B1F38C5749F8D6C050DE2F1525C2F2A4428B736C7AB`. The final patch clips APOD red-mode filters to image bounds; its five visual/navigation regressions passed, followed by all 15 Phase 10 tests on resumption.
- Actual APOD, CelesTrak and JPL requests succeeded on the 1080x2400 Medium_Phone AVD. Inspected APOD/archive/detail, ISS estimates and local pass times, NEO list/detail and missing diameter. After process restart with Wi-Fi/data disabled, APOD metadata/image restored from persistent cache with `CACHÉ VIGENTE`.
- Final APK installed on 2026-12-29; red-mode clipping correction verified with actual APOD content. Process logcat contained zero fatal/Flutter/unhandled-exception/RenderFlex-overflow markers. Pre-commit secret-pattern and prohibited-artifact scans found no matching credentials or APK/signing files staged.
- Evidence under `apps/mobile/artifacts/screenshots/`: `phase10-idle.png`, `phase10-apod.png`, `phase10-apod-detail.png`, `phase10-iss.png`, `phase10-iss-detail.png`, `phase10-world.png`, `phase10-passes.png`, `phase10-neo.png`, `phase10-neo-detail.png`, `phase10-offline.png`, `phase10-red.png`. The world capture supersedes the initial grid-only ISS detail. Observer context is public Monterrey. ISS coordinates describe the spacecraft. APOD imagery retains third-party rights; captures are QA evidence, not reusable image assets.

## Phase 11 current slice

- Added a separate geocentric ephemeris contract and bounded planetary event
  search for longitude conjunctions/oppositions, apparent minimum separation and
  Mercury/Venus greatest elongation. Longitude conjunction and apparent minimum
  remain distinct phenomena.
- Frozen NASA/JPL Horizons fixtures cover eight representative 2025–2027 cases;
  fixed gates are 0.12° angular, 30 minutes for roots and 60 minutes for
  extrema. Runtime code performs no Horizons requests.
- Added NASA GSFC global eclipse catalogue events for 2026–2027. Local contacts
  and visibility are explicitly unavailable; solar safety warning is preserved.
  Added phenomenon-specific observation profiles and a 48-hour weather boundary
  without enabling AstroScore.

## Phase 11 validation so far

- Existing 105 Phase 10 tests plus 10 Phase 11 tests pass (115 total).
- Format and analyzer pass with no issues. Backend five tests and Firestore
  Emulator four rules tests pass with Android Studio JDK 25.
- Final debug APK build passes: 260,996,549 bytes, SHA-256
  `B578C5AA499C6D4C3B58C2ADEDD4AEAD8AB4DA1F0382A87D757E1FBF88CD1BAE`.
- No AVD was connected during this continuation, so no new visual/device claim
  is recorded. Publication remains pending final review.

## Phase 10 boundaries and delivery

- Orbital reference coverage is one frozen epoch/site. Gates: 30 m/component TEME, 0.03 m/s/component velocity, 0.02-degree subpoint, 100 m altitude, eight-second pass timing, 0.3-degree peak. Agreement does not establish actual spacecraft accuracy. Broader dates, maneuvers, polar/grazing passes and physical-device checks remain release work.
- Visibility excludes weather, terrain, extinction and brightness. APOD remains original English until a reliable translation mechanism is reviewed. Offline media depend on prior download and OS eviction. TDB is not relabelled UTC.
- Full TalkBack, tablet/landscape across details, low-end profiling and fleet-wide provider caching remain release gates. Name/namespace/code licence are provisional; AstroScore remains DEMO.
- Remote: `https://github.com/UssielPJ/Astravela.git`. Phase 10 implementation, tests, APK, AVD and pre-commit audit passed. Functional delivery was committed and pushed as `8d28be5179818b6bb499aa1767ea06be5063c149`; local `HEAD` and `origin/main` matched after push. This documentation follow-up records that verification. No Phase 11 work, production deployment, billing or Play publication.

---

# Archived Phase 9 status (superseded above)

Last updated: 2026-12-28 (America/Mexico_City)

## Current implemented capabilities

- Phase 9 replaces the full Flutter presentation with the V2.2 field-observatory system while retaining the Phase 8 domain, repository, controller, cache, permission and offline boundaries.
- The primary shell is now **Inicio · Mapa · Luz · NASA · Agenda**. Existing settings/profile, alerts, forecast, compass, location, event detail, reminder and compatibility routes remain reachable.
- The active palette uses `#07080C`, `#0B0D13`, `#0E1118`, `#D4B475`, `#F2EFE9` and `#9A968E`, with flat rectangular geometry, semantic borders and local Instrument Serif, Inter and JetBrains Mono fonts. Red mode has explicit semantic equivalents and reduced motion remains functional.
- Inicio presents the active station, real forecast provenance/freshness, calculated astronomy, synchronized hourly values and explicit unavailable states. Editorial events and AstroScore remain visibly **DEMO/experimental** and are not mixed with calculated or forecast values.
- Mapa retains the offline 518-star planetarium, real solar-system calculations, time simulation, search, layers, manual gestures, optional sensor tracking, object details, deep links and accessible object list in the new instrument layout.
- Luz retains the Phase 8 MapLibre explorer, bundled Natural Earth context, EOG VIIRS 2024 radiance cells, saved places, comparison, explicit conditions, virtual Cielo and offline operation. It reports relative radiance and nW/cm²/sr only; it does not claim Bortle, SQM or observed sky quality.
- NASA is an honest Phase 9 availability screen. APOD, ISS and NEO are shown as unavailable/pending integration; no key, provider, fixture or background request was added.
- Agenda retains the validated local event calendar, filters, favorites and explicit local reminder workflow in a chronological V2.2 presentation.
- Secondary screens, sheets, dialogs and common controls inherit the flat V2.2 theme without removing the existing weather, location, compass, notification, map or event flows.

## Visual sources and implementation boundaries

- `IDENTIDAD_VISUAL_V2.md` version 2.2 is the sole active visual source. `IDENTIDAD_VISUAL.md` is preserved as archived V2.0 history and points to the active specification.
- The five owner-provided HTML compositions and four screenshots under `docs/design/references/` were used as layout references. Their example values were not copied into runtime data.
- Instrument Serif, Inter and JetBrains Mono are bundled locally with their OFL licences under `apps/mobile/assets/fonts/`; the application makes no runtime font request.
- `AstravelaTokens` centralizes semantic colors, dividers and red-mode equivalents. Reusable instrument headers, editorial bands, metric cells and availability panels reduce screen-specific styling drift.
- Phase 9 changes presentation and navigation only. It introduces no new astronomy claim, weather provider, permission, Firebase dependency, telemetry, account, NASA integration or map service.

## Reproducible validation evidence

- Before Phase 9, local `HEAD` and `origin/main` matched `5e503152006663c955c1339e66e2e4dd0bd8ac3e`; Phase 8 functional delivery remains `2bed207d44d44100f02206cc33ae1be6939d73bf`.
- Final `dart format --output=none --set-exit-if-changed lib test` passed with 82 files unchanged; `flutter analyze` reported no issues; the complete Flutter suite passed 90 tests.
- New widget coverage checks exact theme tokens and local font families, zero-radius geometry, red mode, the five primary destinations, retained secondary routes and NASA at 2× text without overflow.
- Backend lint/build passed and all 5 Node tests passed. Firestore Emulator rules passed all 4 authorization/precision/server-only tests with Android Studio JDK 25. Nothing was deployed.
- Final `flutter build apk --debug` passed in 184.9 seconds. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 260,052,950 bytes, SHA-256 `6D3A619652D15D3CAD197CE245D23833BE187C282078014DE7D79583C758EC69`.
- Package inspection reports `com.astravela.astravela`, minimum API 24 and target API 36. No background-location or exact-alarm permission is present.
- The final APK was installed on the 1080×2400 `Medium_Phone` AVD. Fresh launch requested no permission. Inicio, populated Mapa, Luz, NASA, Agenda, settings, red mode and reduced motion were inspected; app-process logcat contained no fatal, Flutter, overflow or disposed-controller marker.
- A settled debug snapshot reported total PSS about 362 MB and RSS about 476 MB for the whole app. This is emulator/debug evidence only; no FPS, production memory or low-end-device claim is made.
- Evidence under `apps/mobile/artifacts/screenshots/`: `phase9-home.png`, `phase9-map-selected.png`, `phase9-light.png`, `phase9-nasa.png`, `phase9-agenda.png`, `phase9-settings.png` and `phase9-red-mode.png`. Captures contain only the public Monterrey locality label and no raw coordinates.

## Scientific, privacy and product boundaries

- Forecast, calculated, editorial, historical-radiance and DEMO values remain separate and labelled. Unknown values are not rendered as zero.
- EOG upward radiance is not ground-observed zenith brightness. The 1° aggregate is not Bortle or SQM, and potential lower-radiance cells are not access or safety recommendations.
- NASA content is not available in Phase 9. The availability screen must not be interpreted as an active NASA data integration.
- The app starts without an account, Firebase configuration, permission prompt or provider traffic. Open-Meteo is contacted only by existing explicit locality/forecast actions; GPS, notifications and physical orientation remain opt-in under their previous boundaries.
- Saved places, preferences, reminders and caches remain local. No secret, precise private coordinate, APK, keystore, `.env` or `google-services.json` is tracked.

## Known limitations and next gates

- Phase 9 AVD inspection covered one phone resolution. The 2× NASA widget test is deterministic, but compact/tablet layout, landscape coverage across every route and a full TalkBack traversal remain release QA.
- Physical-phone sensor accuracy, notification delivery timing, sustained MapLibre/planetarium performance, battery use and profile/release memory remain unverified.
- NASA/APOD/ISS/NEO, true Bortle/SQM, terrain horizon, atmospheric extinction, official constellation boundaries, deep-sky/satellite layers and a scientifically complete AstroScore remain unavailable.
- Product name, Android namespace and code licence remain provisional. Font, EOG/data-geo, Open-Meteo and any future NASA/provider terms require release-time review.
- Phase 10 has not started. Its scope must be approved separately after the Phase 9 delivery is accepted.

## Delivery state

- Remote: `https://github.com/UssielPJ/Astravela.git`.
- Phase 9 passed implementation, regression, build, AVD visual, accessibility-widget, privacy, secret and artifact gates. This status is part of the audited Phase 9 delivery; local `HEAD` and `origin/main` are verified after publication.
