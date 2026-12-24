# Phase 4 — validated event calendar

## Outcome and acceptance criteria

Deliver a local-first astronomical calendar without regressing the validated Phase 3 application. The shippable slice must include independently checked principal lunar phases, normalized immutable event contracts with provenance and uncertainty, interval queries and durable cache/favorites, location-aware assessment where the existing engine supports it, functional Events list/calendar/search/filters/detail, and a real calculated event on Home. Unsupported eclipse, occultation, satellite, meteor and space-weather capabilities remain explicit future providers rather than simulated data.

Acceptance requires deterministic tests for science and repository behavior, explicit real/forecast/DEMO separation, preserved offline behavior, format/analyze/test/debug-build success, emulator inspection and current documentation/evidence.

## Observed baseline

- Restore point `35af8aa7ad67f4a6416469ea67eb44dd8f95beea` is published at `origin/main`.
- Formatting and analysis pass; all 32 pre-Phase-4 tests pass.
- `meeus-vsop87b-local-2` provides the Sun, Moon and seven planets, civil-day events, twilight, lunar illumination and 48-hour observation windows.
- Events and detail are deterministic DEMO fixtures; AstroScore remains DEMO.
- Open-Meteo activates only after explicit manual locality selection and retains stale offline data.

## Decisions and rationale

- Generate principal lunar phases locally from a dedicated phase solver and freeze independent official reference fixtures. Never infer exact phase instants from illumination percentage.
- Add normalized event contracts in a new events feature; keep phenomenon-specific optional payloads instead of a single mandatory schema.
- Use the existing key/value storage for the bounded phase slice. Evaluate Drift only if provider volume later exceeds a compact JSON cache.
- Merge providers by stable provider-qualified identity and semantic keys; cancellation/update wins by newer source update time. A failed provider preserves cached valid events.
- Only calculate local visibility for categories supported by validated geometry. Unknown remains distinct from not visible.
- Implement no live external catalog that lacks verified terms or requires credentials. Document adapters and contracts for later ingestion.

## Milestones

- [x] Record current official-source/terms findings and independent lunar-phase fixtures.
- [x] Expand event-time validation across sites, seasons, high latitudes and date boundaries.
- [x] Implement principal lunar phase calculation and tests.
- [x] Implement normalized event models, local generator, repository/cache/dedup/update/cancellation and favorites.
- [x] Implement local relevance assessment and notification/navigation contracts.
- [x] Replace Events preview/detail and Home DEMO hero with verified calculated events where available.
- [x] Add widget/domain/repository regression tests.
- [x] Update science, source, model, architecture, roadmap, testing, ADR and project status documentation.
- [x] Run format, analyze, tests and debug APK build; install and inspect Home, Events, monthly calendar and detail on the Android AVD; verify offline cached/calculated content, app logcat and a compact 1.3× text configuration.

## Risks

- Rise/set near the horizon is refraction-sensitive; claims must retain planning tolerances and explicit absent/out-of-range states.
- Principal-phase algorithms and dynamical-time conversion need a stated accuracy envelope and independent references.
- A several-month calendar cannot attach weather beyond the loaded 48-hour forecast.
- Public-provider terms and API stability may block redistribution; blocked providers remain unimplemented.
- Large-text and compact-device behavior may require layout iteration.

## Validation commands and actual results

- Baseline `dart format --output=none --set-exit-if-changed .`: passed, 37 files unchanged.
- Baseline `flutter analyze`: passed with no issues.
- Baseline `flutter test`: passed, 32 tests.
- Final format check: passed, 44 files unchanged.
- `flutter analyze`: passed with no issues.
- `flutter test`: passed, 42 tests.
- `flutter build apk --debug`: passed in 76.0 seconds; SHA-256 `8DC7BAA6283F134686349E1C6E0475ED575D4915853DCAF015E1533B46708593`.
- Installed on the 1080x2400 `Medium_Phone` AVD. Home, chronological Events, monthly calendar and detail were visually inspected without visible overflow. Cached Home data and calculated Events remained available with both network services disabled. App-process logcat was clean. A 360x800 dp-equivalent display at 1.3x text scale showed no overflow marker and the AVD settings were restored afterward.

## Unresolved questions

- Product namespace and code license remain provisional even though the owner/repository are now confirmed.
- Commercial Open-Meteo policy remains pending owner/legal approval. IMO permits attributed extracts under its published reuse policy, but Astravela does not yet ingest or republish its catalog.

## Next safe actions

Publish the coherent Phase 4 commit. Tablet, 2x text, TalkBack and physical-device profiling remain later QA; add external providers only after their schemas, licensing and validation gates are recorded.
