# Roadmap

## P0 — Foundation and local vertical

Flutter Android scaffold, domain/provider contracts, deterministic repository, design tokens, five-tab shell, home/detail/previews, tests, CI, documentation and deny-by-default emulator configuration.

## P1 — Validated data slice

- Confirm product name, namespace, license and repository owner.
- Add timezone-safe location selection (manual first) and a typed weather adapter with cache/provenance.
- Select a local astronomy engine; validate Sun/Moon/planet fixtures against JPL Horizons before UI exposure.
- Define AstroScore v0 methodology and missing-factor behavior; retain DEMO label until validation is approved.

## P2 — Events, forecast and alerts

Normalized ingestion, event calendar/detail, weather forecast, local notifications, deep links and idempotent scheduling. Firebase remains optional until emulator rules tests pass and privacy/cost review is approved.

## P3 — Instruments and maps

True-north compass with sensor quality/manual fallback, scientifically calculated planetarium, authorized MapLibre tiles and dated VIIRS layers. Performance gates precede AR or 3D.

## Dependencies

Provider legal review → normalized adapters → caches → user-facing live data. Astronomy reference validation → event geometry → compass/planetarium. Privacy and permission UX → GPS/alerts. Billing approval → any paid cloud scheduler or commercial data plan.

