# Phase 3 — validated local astronomy

## Outcome and acceptance criteria

Extend the existing engine-neutral astronomy boundary into an offline local engine for the Sun, Moon and eight planets; validate position, lunar illumination, rise/set/transit and twilight behavior against frozen independent references; expose only validated values in the existing home/forecast UI; preserve all Phase 2 behavior and DEMO labels for unvalidated claims.

Acceptance requires format, analyze, tests and debug APK to pass; an available emulator must install/open the APK without fatal Flutter/layout errors; evidence and limitations must be recorded in `docs/PROJECT_STATUS.md`.

## Observed baseline

- Worktree contains the user's pre-existing `PROMPT_MAESTRO_CODEX.md` change and the uncommitted Phase 2 implementation. Preserve both.
- Baseline on 2026-12-23: `flutter test` passed all 22 tests.
- `astronomia` 1.1.1 is MIT, pure Dart and offline. It supplies Meeus algorithms and VSOP87B series for Mercury through Neptune, but has a small ecosystem and no upstream JPL-grade validation claim.
- Existing engine exposes only airless positions for Sun, Moon and Jupiter and explicitly rejects illumination/events/twilight.

## Decisions and rationale

- Retain `astronomia` behind `AstronomyEngine`; it already supplies the necessary primitives and avoids an Android-only platform channel. Broader independent fixtures, not library reputation, decide which outputs are user-facing.
- Use WGS84 observer coordinates, UTC internally and IANA zones only to derive/present civil-day boundaries.
- Position output is topocentric, airless apparent-of-date. Optional standard refraction is a separately labelled presentation transform and is not used for JPL AIRLESS comparisons.
- Derive daily events by bracketed numerical search over the requested local civil day. Missing crossings remain null with an explicit polar/circumpolar state.
- Freeze official JPL Horizons responses as test fixtures; Horizons remains validation-only and is never called at runtime.

## Milestones

- [x] Read required product/science/architecture sources and preserve worktree.
- [x] Run 22-test baseline.
- [x] Expand engine models and all nine body positions.
- [x] Add lunar illumination, solar/twilight and generic rise/set/transit calculations.
- [x] Add observation-window calculator and weather-aware distinction.
- [x] Freeze/parse JPL reference evidence and publish error statistics; document the USNO numerical-service blocker without fabricated data.
- [x] Integrate validated solar/lunar/planetary values without removing unrelated DEMO labels.
- [x] Complete format/analyze/tests/build/emulator/visual checks.
- [x] Update science, architecture, data, testing, roadmap, ADR and project status.

## Risks

- Horizons conventions must match observer height, UTC, apparent-of-date and AIRLESS output exactly.
- Azimuth is unstable near zenith; use spherical separation/elevation in addition to circular azimuth error.
- Standard atmosphere is not actual weather; sunrise/set conventions must not be confused with geometric twilight thresholds.
- High-latitude local days can have no crossings, and DST civil days can be 23 or 25 hours.
- The package's maintenance/adoption remains a supply-chain risk even if numerical gates pass.

## Validation commands and actual results

- `flutter test` baseline: passed, 22 tests.
- Final `dart format --output=none --set-exit-if-changed .`: passed, 37 files unchanged.
- Final `flutter analyze`: passed with no issues.
- Final `flutter test`: passed, 32 tests.
- Horizons 45-case matrix: equatorial max/mean 0.00812°/0.00070°; horizontal max/mean 0.00825°/0.00088°; elevation max 0.00752°; distance max 0.00931%.
- Final `flutter build apk --debug`: passed in 36.1 seconds; SHA-256 `2B60413A3F4439B2CB0237DA9ABE929999C2ED2892E5825EFAFD5FD845B56F8E`.
- Installed/opened on `Medium_Phone`; five Phase 3 screenshots retained and logcat/layout scan clean.

## Unresolved questions

- Product name, Android namespace, repository owner and code license remain owner decisions.
- Commercial Open-Meteo policy remains outside this phase.
- Light-pollution data remains unavailable; AstroScore cannot claim it.

## Next safe actions

Broaden independent event validation and calibrate target-specific observation profiles before replacing the DEMO AstroScore or starting compass/planetarium work.
