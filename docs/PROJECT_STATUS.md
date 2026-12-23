# Project status

Last updated: 2026-12-23 (America/Mexico_City)

## Implemented

- Flutter 3.47.6 Android app with provisional `com.astravela.astravela` namespace, Riverpod 3.5.0 and go_router 18.2.1. The Phase 2 manual locality, IANA time, Open-Meteo 48-hour forecast/cache/offline behavior, cinematic UI, navigation, red mode and reduced motion remain intact.
- Offline `meeus-vsop87b-local-2` engine behind the package-independent `AstronomyEngine` contract. It accepts UTC, WGS84 observer/elevation, IANA civil-day context and Sun/Moon/Mercury/Venus/Mars/Jupiter/Saturn/Uranus/Neptune identifiers.
- Topocentric apparent-of-date RA/declination, true-north airless azimuth, geometric elevation, observer distance, above/below-horizon state and optional separately labelled standard refraction for all nine bodies.
- Local rise, set, transit and maximum-elevation searches with explicit normal/always-above/always-below states. Missing polar/circumpolar events remain null, never synthetic midnight values.
- Sunrise/sunset use the USNO `-0.8333°` convention; civil, nautical and astronomical twilight use geometric `-6°`, `-12°` and `-18°`. Astronomical-darkness intervals handle polar day/night, midnight crossings and 23/25-hour IANA days.
- Lunar illuminated fraction, phase angle, phase-cycle elongation and waxing/waning state remain distinct. Solar, lunar and seven planetary positions are calculated for up to the loaded 48 forecast hours without runtime astronomy network calls.
- Reusable observation-window calculator separates geometric eligibility from weather-estimated conditions. It incorporates target height, astronomical darkness, Moon separation/illumination and available Open-Meteo cloud/precipitation samples, never extends beyond the loaded forecast and never treats missing weather as favorable.
- Home and the functional forecast page now label calculated lunar fraction/position, solar position, sunrise/sunset, astronomical darkness, all seven planetary positions and per-planet geometric/weather-estimated windows. They reuse controller state without duplicate provider requests. The event, editorial object cards and AstroScore remain clearly DEMO; above-horizon status explicitly does not guarantee visibility.
- Position results are memoized by engine version, locality, elevation, UTC and body in a bounded in-memory cache. Calculations happen in the controller after data loading, not during widget rebuild.

## Validation evidence

- Baseline before Phase 3: all 22 existing tests passed.
- `dart format --output=none --set-exit-if-changed .`: passed, 37 files unchanged.
- `flutter analyze`: passed with no issues.
- `flutter test`: 32 tests passed. Coverage includes Phase 2 regressions plus circular coordinate separation, nine-body topocentric positions/range, lunar illumination, rise/set/transit, twilight, polar day/night, midnight darkness, DST, observation windows, missing weather, AstroScore unknown factors, synchronized UI and offline local calculation.
- Frozen JPL Horizons API v1.3/DE441 matrix: 45 position/range fixtures (nine bodies × Montemorelos, Quito, Sydney, New York and Tromsø across winter/equinox/solstice cases). Equatorial spherical error mean/max `0.00070°/0.00812°`; horizontal mean/max `0.00088°/0.00825°`; maximum elevation error `0.00752°`; maximum observer-distance relative error `0.00931%`.
- Five Horizons lunar-illumination references cover `1.09%–98.16%`; the documented gate is 0.8 percentage points. Montemorelos sunrise/set, astronomical dawn/dusk, solar transit, Moon rise/set/transit and maximum elevations derived from one-minute Horizons AIRLESS elevations pass within 90 seconds and `0.03°`.
- `flutter build apk --debug`: passed in 36.1 seconds on the final run. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 202,737,502 bytes, SHA-256 `2B60413A3F4439B2CB0237DA9ABE929999C2ED2892E5825EFAFD5FD845B56F8E`.
- Final APK installed and opened on the `Medium_Phone` 1080×2400 Android AVD. Monterrey loaded real forecast plus calculated solar/lunar/planetary data and 48-hour-bounded windows. Visual review found no visible overflow; logcat contained no fatal exception, Flutter error or `RenderFlex overflowed` marker.
- Visual evidence: `apps/mobile/artifacts/screenshots/phase3-home.png`, `phase3-astronomy.png`, `phase3-planets.png`, `phase3-windows.png` and `phase3-forecast.png`.
- Final diff check passed. Secret-pattern scan found no API/private-key markers. No commit, remote, push, Firebase deployment, paid service or production publication was performed. The pre-existing user edit in `PROMPT_MAESTRO_CODEX.md` remains untouched.

## Known limitations/blockers

- Astravela name, Android namespace, GitHub owner/repository and code license still require owner confirmation before publication.
- Open-Meteo's free endpoint remains non-commercial/no-SLA; production plan, attribution placement and shared-cache topology require product/legal approval.
- `astronomia` 1.1.1 is MIT and met the current gates, but has a small maintainer/adoption base. Delta-T is approximate; live Earth-orientation/polar-motion data, terrain horizon and actual atmospheric refraction are absent. This engine is not approved for occultations, eclipse circumstances or telescope pointing.
- The 45-case position matrix is geographically/seasonally broad, but numerical event-time validation currently uses one Montemorelos civil day. Polar and DST cases are behavioral assertions. More sites/dates and horizon-grazing events are required before stronger event-accuracy claims.
- The USNO one-day numerical service returned HTTP 500 during Phase 3. Official definitions were reviewed, but no USNO numerical fixture was invented; independent USNO solar/lunar event comparison remains blocked on service availability.
- Lunar illumination differs by up to the accepted 0.8 percentage-point gate because runtime illumination is a Meeus geocentric approximation while Horizons reports a topocentric disk fraction. Validated principal-phase prediction is not implemented.
- Observation windows are planning estimates with provisional generic thresholds, not visibility guarantees. They do not include terrain, transparency/seeing, target magnitude/size calibration or light pollution. AstroScore remains DEMO; the 70% coverage gate is not evidence of accuracy.
- Visual QA still covers one 1080×2400 AVD. Compact/tablet, 1.3×/2× text, TalkBack, low-end physical-device profiling and broader offline/manual cases remain pending.

## Next recommended slice

First confirm identity/package/license and commercial provider policy. Then broaden independent rise/set/twilight/lunar validation across high-latitude, southern and horizon-grazing cases; add validated principal lunar phases and target-specific observation profiles. Calibrate the weather/lunar/geometry model with documented evidence before replacing the DEMO AstroScore. After those gates, proceed to sensor-quality-aware true-north compass and a scientifically calculated planetarium without adding AR/3D until performance and accessibility pass.
