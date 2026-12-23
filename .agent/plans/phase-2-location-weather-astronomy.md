# Phase 2: location, weather and astronomy preparation

## Outcome and acceptance criteria

Deliver a manual, permission-free locality flow backed by Open-Meteo geocoding; persist the selected locality; render timezone-correct local date/time; fetch and persist a typed hourly Open-Meteo forecast with bounded timeout/retry behavior; expose cache, stale, offline, missing and forecast states without hiding remaining DEMO content; define an astronomy-engine contract and an experimental Sun/Moon/Jupiter proof of concept; document AstroScore v0 and scientific limitations.

Acceptance requires automated tests for locality persistence, timezone/date boundaries, provider parsing, cache/offline/stale/network failures, synchronized hourly selection and astronomy reference fixtures. `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test` and `flutter build apk --debug` must pass. Emulator/device visual validation is attempted when available.

## Observed baseline

- Git `main` at `faaab5b`; existing user modification in `PROMPT_MAESTRO_CODEX.md` must remain untouched.
- No Git remote is configured; product owner, public repository, final Android identifier and license remain unresolved, so no publication is permitted.
- Baseline on 2026-12-23: 7 Flutter tests passed and `flutter analyze` reported no issues.
- Secret-pattern scan found no credentials/private keys.
- Phase 1 uses a deterministic fake repository and explicit DEMO provenance.

## Decisions and rationale

- Open-Meteo geocoding and forecast APIs: no client key, documented IANA timezone/elevation fields and required hourly variables. Request Unix timestamps and convert through the IANA timezone database to preserve DST transitions.
- Manual locality only. No Android location permission is added; a GPS provider contract is left as an extension boundary.
- Persist non-sensitive selected locality and forecast JSON locally. Cache is shown immediately and refreshed only when expired or explicitly requested; UI rebuilds never trigger HTTP requests.
- Keep event, lunar illumination, darkness, objects and AstroScore marked DEMO. Weather measurements receive forecast provenance and source/update/staleness context.
- Astronomy remains behind an engine-neutral contract. The proof of concept and its JPL reference fixtures are experimental and are not wired into user-facing values until tolerances are established across a broader matrix.

## Milestones

- [x] Read project instructions, visual/scientific/security documents and inspect Git.
- [x] Run baseline tests/analyzer and secret scan.
- [x] Add typed location/time/weather domain and persistence/network adapters.
- [x] Add locality selection and integrate live/cached forecast into the existing home.
- [x] Add astronomy contract, proof of concept, reference fixtures and AstroScore v0 methodology.
- [x] Add automated tests and update architecture/data/science/status documentation.
- [x] Run full validation, build APK and perform available device/emulator inspection.

## Risks

- Direct client calls use the provider's non-commercial endpoint; a commercial release needs a plan/terms decision and likely a shared backend cache.
- Provider model fields can be derived rather than directly measured; the UI must call them forecasts, not observations.
- Timezone database versions can change; tests use stable historical/fixed examples and explicit IANA identifiers.
- A small astronomy proof of concept cannot establish production precision; results remain non-user-facing and tolerances provisional.

## Validation commands and actual results

- `flutter test`: baseline passed, 7 tests.
- `flutter analyze`: baseline passed, no issues.
- Secret-pattern `rg` scan: no patterns found.
- `dart format --output=none --set-exit-if-changed .`: passed, 32 files unchanged.
- `flutter analyze`: passed, no issues.
- `flutter test`: passed, 22 tests.
- `flutter build apk --debug`: passed; 202,737,502-byte APK, SHA-256 `CBF5ED55E538F804984F2EE49EAF3EE0A0A08EC88C121817BA61B62DF1BE9EEF`.
- `Medium_Phone` AVD: installation, launch, manual locality search, live forecast and visual/logcat inspection passed.

## Unresolved questions

- Owner, public repository name, final Android application ID and project license require user confirmation before publication.
- Commercial Open-Meteo plan/attribution presentation and production backend cache require product/legal approval.
- Final astronomy engine approval requires a larger Horizons fixture matrix and performance measurements.

## Next safe actions

Implement local-only adapters and UI, preserving the existing architecture and identity. Do not publish, request GPS permission, enable paid services or deploy Firebase.
