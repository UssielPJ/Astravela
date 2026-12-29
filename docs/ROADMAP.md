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
- Pending: name/namespace/license decisions, production provider terms and broader tablet/2× text/TalkBack/physical-device QA. GitHub ownership is confirmed and USNO numerical fixtures now cover Phase 4 event validation.

## P2 — Events, forecast and alerts (local reminder slice implemented)

Principal lunar phases and seasons use normalized local generation, cache, favorites, calendar/detail and typed deep links. Their precise validated events now support offline local reminders, explicit Android permission, quiet hours, bounded idempotent reconciliation, history and cancellation. Unsupported/DEMO categories remain visibly unavailable. Firebase/FCM contracts, restrictive rules and a mock sender are prepared but real remote delivery, authentication, App Check, billing and scheduled functions remain pending explicit approval.

## P3 — Instruments and maps

The offline scientific planetarium, opt-in foreground GPS, true-north compass and physical camera tracking are implemented with manual/unavailable-sensor fallbacks. Phase 8 adds a local Natural Earth/MapLibre base, a dated regional EOG VNL V2.2 radiance aggregate, virtual planning, explicit weather/astronomy, saved places and variable-by-variable comparison. Next: physical-device calibration/performance evidence, persisted sky-object favorites, broader accessibility QA, finer authorized COG/PMTiles regions and an approved production basemap. Performance, licensing and safety gates precede worldwide tiles, AR or 3D.

## Dependencies

Provider legal review → normalized adapters → caches → user-facing live data. Astronomy reference validation → event geometry → compass/planetarium. Privacy and permission UX → GPS/alerts. Billing approval → any paid cloud scheduler or commercial data plan.
# Phase 4 delivery note

The first local-first event slice is complete: principal lunar phases, equinoxes/solstices, repository/cache/favorites and functional list/month/detail/Home surfaces. External eclipse, meteor, satellite, aurora, occultation and planetary-event providers remain future gated work. Notification execution remains disabled until permission UX, timezone rescheduling, cancellation and device tests exist.
# Phase 10 — Scientific space sources

Implemented explicit NASA Science APOD loading/archive/viewer, CelesTrak ISS OMM caching/local SGP4 estimates and pass geometry, and JPL CAD NEO list/detail with provenance and uncertainty. Verification and delivery evidence live in PROJECT_STATUS. Release gates remain broader orbital fixtures, physical-device/accessibility QA, reliable reviewed translation, and provider approval for fleet-wide shared caching. No Phase 11 work is included.
