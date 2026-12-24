# Testing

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

Provider tests use frozen payloads and injected HTTP/storage boundaries; automated tests never depend on live network. Horizons fixtures record query parameters in the test and science document. Goldens are deferred until bundled fonts and stable target dimensions are approved. Before sensor work, test wrap-around, axis remapping, calibration/accuracy and unavailable hardware.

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
