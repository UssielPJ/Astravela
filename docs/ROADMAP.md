# Roadmap

## P0 — Foundation and local vertical

Flutter Android scaffold, domain/provider contracts, deterministic repository, design tokens, five-tab shell, home/detail/previews, tests, CI, documentation and deny-by-default emulator configuration.

## P1 — Validated data slice (implemented; policy decisions pending)

- Confirm product name, namespace, license and repository owner.
- Implemented manual Open-Meteo locality search, local persistence and IANA timezone/date handling without GPS permission.
- Implemented typed Open-Meteo hourly adapter, persistent 90-minute cache, provenance and stale/offline fallback.
- Expanded the offline Meeus/VSOP87 engine to nine bodies, topocentric position/range, lunar illumination, rise/set/transit and solar twilight. A 45-case Horizons matrix and event fixtures now gate the solar/lunar/planetary planning values exposed in the UI.
- Added AstroScore v0.1 contract and missing-factor behavior; the UI correctly retains the DEMO score because validated darkness/lunar/object factors are unavailable.
- Added separate geometric and weather-estimated observation-window contracts. AstroScore remains DEMO pending calibration and stronger object-specific evidence.
- Pending: owner/name/namespace/license decisions, production provider terms, broader device QA, USNO numerical fixture availability and wider event validation by site/date.

## P2 — Events, forecast and alerts

Normalized ingestion, event calendar/detail, weather forecast, local notifications, deep links and idempotent scheduling. Firebase remains optional until emulator rules tests pass and privacy/cost review is approved.

## P3 — Instruments and maps

True-north compass with sensor quality/manual fallback, scientifically calculated planetarium, authorized MapLibre tiles and dated VIIRS layers. Performance gates precede AR or 3D.

## Dependencies

Provider legal review → normalized adapters → caches → user-facing live data. Astronomy reference validation → event geometry → compass/planetarium. Privacy and permission UX → GPS/alerts. Billing approval → any paid cloud scheduler or commercial data plan.
