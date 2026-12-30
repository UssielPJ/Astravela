# Testing

## Phase 11 validation

`planetary_event_search_test.dart` validates wrapped roots, geocentric versus
topocentric separation, stable IDs, half-open windows, extrema and fixed JPL
Horizons gates. `phase11_event_provider_test.dart` validates the global-only
NASA eclipse boundary and phenomenon-specific profile semantics. Horizons is
fixture-only; do not claim local eclipse contacts, meteor drift, Bortle/SQM or
physical-device timing from this phase's test/emulator evidence.

## Current pyramid

- Pure Dart tests assert deterministic fixture provenance, locality JSON persistence, geocoding parsing, IANA midnight/DST transitions, all weather fields, malformed series, fresh/stale cache behavior, network failure, AstroScore missing-factor behavior and nine-body Horizons tolerances/events.
- Widget tests cover home DEMO disclosure, five tabs, synchronized DEMO selection, synchronized real forecast metrics, repository-backed detail, preliminary destinations and red/reduced-motion settings.
- `flutter analyze`, format checking and debug APK build are CI gates.

## Commands

```powershell
cd apps/mobile
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

Provider tests use frozen payloads and injected HTTP/storage/sensor boundaries; automated tests never depend on live network or physical sensor values. Horizons fixtures record query parameters in the test and science document. Goldens are deferred until bundled fonts and stable target dimensions are approved.

Manual visual QA matrix: 360×800, 390×844 and tablet widths; 1.0/1.3/2.0 text scale; red/default; reduced motion on/off; TalkBack semantics; loading/error/empty/offline; portrait and supported rotations.

## Phase 3 scientific matrix

- 45 JPL Horizons position/range fixtures: nine bodies × Montemorelos, Quito, Sydney, New York and Tromsø across solstice/equinox/winter dates.
- Great-circle angular assertions cover azimuth/RA wrap and avoid misleading azimuth-only error near zenith. Gates: `<0.12°` spherical position, `<0.10°` elevation and `<0.2%` distance.
- Five Horizons lunar-illumination fixtures use a justified 0.8 percentage-point gate.
- One-minute Horizons AIRLESS crossings validate Montemorelos sunrise/set, astronomical dawn/dusk, solar/lunar transit and Moon rise/set within 90 seconds; maximum elevation gates are `0.02–0.03°`.
- Behavioral coverage includes civil/nautical/astronomical twilight, polar day/night, absent events, midnight-spanning darkness, 23-hour DST day, all-body transit, coordinate circularity, observation-window grouping, missing weather, AstroScore unknown factors and offline local calculation.
- The USNO one-day numerical service returned HTTP 500 on 2026-12-23. This is documented as blocked rather than replaced with invented fixtures.
# Phase 4 evidence

The suite now contains 42 passing tests. New coverage includes 49 USNO-referenced 2027 lunar phases, four seasonal instants, southern/equatorial/polar one-day cases, stable serialization and identifiers, interval cache/offline fallback, deduplication/cancellation, persistent favorites, combined filters and list/calendar/detail navigation. Final format, static analysis and debug APK build also pass. Manual AVD evidence covers Home, Events list and detail; the monthly/offline/logcat rerun remains explicit pending work after the AVD stopped.

# Phase 5 evidence

- Catalog gate: exactly 518 unique, in-range BSC5P entries with `V <= 4.0`; 243 IAU common-name joins; Sirius and HR 7001 search checks.
- Science gate: the independent Meeus Theta Persei proper-motion/precession example within `0.001°`; perspective project/unproject across north; finite near-zenith behavior and field-of-view culling.
- Provider gate: five-event IMO 2027 extract, edition/source attribution, Perseid radiant/ZHR and JSON round trip. ZHR semantics remain explicit.
- Widget gate: an injected manual locality and local catalog exercise typed Jupiter/time deep link, offline render surface, Sirius search/selection, constellation shortcuts and scientific layer controls without HTTP.
- Existing event, astronomy, weather, storage, Home, Events, red-mode and reduced-motion suites remain regression gates.
- Closing run: 48 tests passed, format found 53 unchanged files and static analysis found no issue. The final copy-only correction was followed by all 7 widget-flow tests and a fresh debug APK build.
- Manual AVD evidence at 1080×2400 covers overview, Sirius search/detail, Jupiter, layers, time, red mode and below-horizon Orion. Process logcat was clean. `gfxinfo` exposed no Flutter frames on this emulator/toolchain, so FPS/jank is not asserted; profile-mode physical-device profiling remains pending.

# Phase 6 automated and Android evidence

- Pure fixtures cover rear-camera `−Z` extraction from known Android matrices, magnetic/true sign convention, vector slerp, north wrap, three-dimensional separation, stale/unreliable quality, zenith handling, below-horizon state and solar exclusion.
- Widget/provider tests prove location acquisition is not invoked before the explicit button, denied permission retains manual fallback, the simulated orientation stream receives declination once and cancellation stops the controller.
- Existing offline planetarium, astronomy, weather, event, navigation and accessibility flows remain regression gates.
- Emulator checks can validate permission/error UI and synthetic postures only. They cannot establish magnetometer calibration, real-world heading error, motion latency, interference behavior or battery cost.

## Physical Android validation protocol

1. Install the debug APK on a phone with location and a rotation-vector sensor. Clear app data, launch, and verify no permission dialog appears.
2. Open locality selection, tap **Usar mi ubicación**, first grant approximate permission, and verify the app labels it approximate, asks for an IANA zone and does not display/log raw coordinates. Repeat after granting precise permission. Test denial, **No volver a preguntar**, revoked permission and disabled location service; manual search must always work.
3. Outside and away from vehicles, magnets, cases or steel structures, compare north/east/south/west against a trusted local reference. Record phone model, Android version, location, UTC time, Android quality message and error; do not commit the exact private location.
4. With the screen facing the observer, point the rear camera horizontally toward each cardinal, then to elevations near 0°, 45° and 80°. Repeat portrait and landscape. Verify direction is continuous across 359°→0° and near zenith changes to neutral movement guidance.
5. Select the Moon, a bright planet and a bright star from Cielo, open **Localizar con brújula**, and compare against an independent sky chart. Verify below-horizon messaging. Confirm the Sun control is disabled and a target within 15° of the Sun suppresses guidance; never perform a visual solar alignment.
6. Enable physical tracking in Cielo, rotate/tilt slowly and rapidly, then touch-drag to return to manual mode. Background/foreground the app and leave both Cielo and Brújula; confirm sensor updates stop and resume only when explicitly active.
7. Repeat with red mode and reduced motion, 1.3×/2× font, TalkBack, airplane mode and a metal/magnetic interference case. Capture only screens without coordinates and scan process logcat for fatal/Flutter/overflow/disposed-controller markers.
8. For performance, use a profile build on at least one lower/mid-range device and record frame timing, input-to-display latency and battery drain over a fixed 15-minute tracking session. Until this exists, make no physical accuracy, latency, FPS or battery claim.

# Phase 7 notification evidence and protocol

Automated tests cover deterministic IDs, supported/unsupported event precision, quiet-hour timezone transitions, expiration without late flooding, caps/horizon, deduplication, denied-permission drafts, cancellation, offline persistence, payload/deep-link rejection and JSON/read state. Widget coverage proves neither launch nor opening `/alertas` requests permission; only the explicit local test does. Backend tests cover payload rejection, idempotency, claim leases/retry and the distinction between accepted and delivered. Firestore emulator tests cover public reads, rejected public writes, owner isolation and server-only jobs.

Manual Android checks use a clean install: confirm no startup prompt; open the centre; explicitly send the labelled non-astronomical test; grant/deny permission; inspect the system notification; tap it from background/terminated process and verify `/alertas`; schedule, modify and cancel one supported precise event; inspect the AlarmManager entry; repeat offline; reboot; revoke permission; and scan process logcat. Repeat on a physical phone from at least two OEMs before any delivery-timing claim, because an emulator cannot validate Doze/OEM latency, reboot reliability or real user receipt.

# Phase 8 map evidence protocol

Automated tests gate the 2024 source metadata/unit/version, exact EOG fixture, half-open cell lookup/out-of-coverage unknown, relative legend boundaries, great-circle distance, corrupt-data failure, saved-place persistence/removal, virtual selection, layer switch/opacity, no network on interaction, explicit-only weather/astronomy and principal-location timezone gate.

Manual Android validation confirms no startup GPS prompt; Natural Earth context; EOG attribution; north-up pan/pinch/zoom and scale; layer switch/opacity/legend; numeric cell query; explicit public-locality weather/astronomy; saved-place edit/delete/compare; potential-cell exploration; and labelled virtual Cielo with sensor tracking absent. Repeat offline, red mode and reduced motion, then scan process logcat. Do not capture a private home coordinate. Emulator evidence cannot establish low-end GPU, physical-network or full accessibility performance.

# Phase 9 visual evidence protocol

Automated gates verify exact V2.2 colors and local font families, rectangular component geometry, red-mode token replacement, the five primary destinations, retained settings/alerts/event/forecast/sky flows, honest NASA unavailable states and a 390 × 884 view at 2× text. Domain/science, sensors, notification, weather, map, backend and Firestore-rule suites remain unchanged regression gates.

For manual QA, inspect Inicio, Mapa, Luz, NASA and Agenda individually against `docs/design/references/`, then profile/settings, alerts, forecast, compass, location, event detail and reminder sheets. Use default and red modes, reduced motion, 1.0×/1.3×/2× text, portrait/landscape and compact/tablet dimensions available in the emulator. Confirm 48 dp targets, no overflow, no raw private coordinates in screenshots and no fatal/Flutter/overflow marker in process logcat. HTML example values must never appear as live values. Physical-phone TalkBack, sensors, notification timing and profile performance remain separate release gates.
# Phase 10 validation protocol

`space_science_data_test.dart` covers current APOD schema/media/UTC date parsing, safe source links, persistent cache/stale recovery; ISS CSV/OMM parsing, wrong catalog/incomplete rows, two-hour forced-refresh reuse, rate-limit stale fallback, independent TEME/subpoint/pass fixtures and stale-element refusal; CAD schema version, uncertainty interval, null diameter, AU/km/LD conversion and concurrent-request deduplication. A controller test asserts zero provider calls on creation and independent provider failures. Existing NASA navigation and 2x text tests now cover the explicit-load state.

Run the entire mobile suite and analyzer, backend tests and local Firestore rule tests before the APK gate. Firebase CLI must resolve Android Studio's JDK 25 through both JAVA_HOME and PATH; the machine's default Java shim is Java 8.

Manual Android protocol: launch with no provider or permission action; open NASA; load actual providers; inspect current APOD/credits/original text/archive/viewer, ISS estimates/epoch/trajectory and selected-locality pass times, NEO list/detail/unknown diameter/uncertainty. Repeat from persisted cache offline, verify partial errors, and inspect red mode and 2x text. Record genuine provider refusals rather than substituting fixtures. Scan process logcat and capture only public-locality context. An emulator cannot establish physical-network reliability or complete TalkBack behavior.
