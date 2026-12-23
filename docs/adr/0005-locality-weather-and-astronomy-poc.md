# ADR 0005: manual locality, cached Open-Meteo and isolated astronomy proof of concept

- Status: accepted for Phase 2
- Date: 2026-12-23

## Context

Astravela needs locality-aware time and real weather without requesting precise GPS permission or introducing paid infrastructure. It also needs an offline astronomy direction that can be validated independently before scientific values reach the UI.

## Decision

Use Open-Meteo's geocoding endpoint for explicit user searches and its forecast endpoint for hourly temperature, humidity, total/layer cloud cover, wind, precipitation, visibility and dew point. Store only the selected locality and the latest normalized forecast in Android local preferences. Fetch after explicit selection, when the 90-minute cache expires, or on explicit refresh. Use two bounded attempts with an eight-second timeout and fall back to stale cached data when available.

Request Unix timestamps and convert instants with the bundled IANA timezone database. Do not add Android GPS/location permissions. A provider contract reserves that future integration boundary.

Use the MIT `astronomia` Dart package as an isolated Meeus/VSOP87 proof of concept because it runs offline and is easy to test across Flutter targets. Keep an engine-neutral Astravela contract. Freeze independent JPL Horizons fixtures for Sun, Moon and Jupiter; do not expose calculated values until a broader reference matrix, tighter per-body tolerances and performance review pass.

## Consequences

- The initial app remains usable without a network or selected locality and continues to disclose DEMO event/astronomy values.
- Direct Open-Meteo access is suitable for this non-commercial validation slice, not an approved commercial production topology. Attribution and plan selection remain required before release.
- Shared preferences are acceptable for non-critical locality/cache data, not accounts, secrets or irreplaceable data.
- The astronomy package is an experimental implementation detail behind a contract and can be replaced without changing screens or domain consumers.
