# Project status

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
