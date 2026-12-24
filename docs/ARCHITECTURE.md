# Architecture

## Current shape

```mermaid
flowchart TD
  UI[Flutter screens and design system] --> C[Riverpod controllers]
  C --> R[ObservatoryRepository interface]
  R --> F[Deterministic editorial/demo repository]
  C --> L[LocationRepository]
  C --> W[WeatherRepository]
  L --> G[Open-Meteo geocoding]
  W --> O[Open-Meteo forecast]
  L --> P[Local preferences]
  W --> P
  UI --> G[go_router]
  F --> D[Immutable domain models + provenance]
  X[Future real adapters] -. replace .-> F
  X -. cached normalized data .-> D
```

The mobile app is feature-first. Domain models have no Flutter, Firebase or transport dependency. Screens observe controllers, which consume repository interfaces. The editorial event/object repository remains deterministic and DEMO. Phase 2 adds independent manual-location and weather repositories; selecting a locality is the only action that activates provider traffic.

The selected locality and one normalized forecast are non-critical local preferences. The cache has a 90-minute validity window. A fresh cache avoids a request; an expired cache triggers one bounded refresh and remains available as explicitly stale data if the network fails. Rebuilding widgets never performs HTTP calls.

## Future information flow

```mermaid
sequenceDiagram
  participant S as Scheduled ingestion
  participant P as Scientific/weather provider
  participant N as Normalizer + validation
  participant C as Cache/public dataset
  participant A as Mobile app
  S->>P: Bounded request with backoff
  P-->>N: Source payload + timestamps
  N->>C: Typed data + provenance + TTL
  A->>C: Cached query, never per-frame
  C-->>A: Normalized response / stale status
```

UTC is stored; IANA timezone is presentation context. Forecasts request Unix instants and use the bundled timezone database so date boundaries and DST transitions are evaluated on-device. Provider DTOs terminate at adapters. High-frequency orientation and rendering stay on-device. Firebase, if approved, separates public normalized data from private preferences.

The `AstronomyEngine` domain contract is independent of packages and covers positions, equatorial/horizontal coordinates, observer distance, rise/set/transit, twilight and lunar illumination. `MeeusAstronomyEngine` now implements the Sun, Moon and Mercury through Neptune locally. Its adapter owns Julian time/Delta-T, topocentric parallax, true-north horizontal conversion, optional labelled refraction and civil-day event searches; package records never reach the UI.

After a forecast load, the controller calculates at most 48 matching hourly solar/lunar/planetary snapshots once and memoizes body positions by engine version, locality, UTC instant and body. The home chart renders the first eight; windows can consume the complete loaded forecast. Widgets only render immutable values. The cache is bounded to 512 entries and is invalidated naturally by a version/location/time key change. Observation-window calculation is a pure domain service: geometric eligibility and weather-estimated eligibility are separate outputs.

## Error model

The implemented controller exposes loading, ready, empty, offline and recoverable error states. Future adapters must map timeout, rate limit, invalid payload, stale cache and authorization failures to typed failures instead of exceptions leaking into UI.

See ADRs for platform, state/router, cloud and scientific strategy.
# Phase 4 event flow

`EventsController` consumes `AstronomicalEventRepository`, selected locality and favorite storage. `CachedEventRepository` orchestrates independent providers, normalizes interval results, merges stable semantic identities and persists bounded JSON. `LocalCalculatedEventProvider` currently emits lunar phases and seasons. Presentation reads controller state only; it never calls a source or astronomy package directly. Home uses the same repository and localization path, avoiding a second event-fetch lifecycle.

# Phase 5 planetarium flow

`AssetStarCatalogRepository` decodes the versioned local asset once. `StellarPositionEngine` is pure Dart and owns epoch propagation, mean-of-date precession and horizontal conversion. `SkyMapController` joins star snapshots with the existing nine-body `AstronomyEngine`, calculates grids/ecliptic outside rendering, and owns camera, layers, selection and simulation time. `SkyMapPainter` only projects/culls/draws immutable state inside a `RepaintBoundary`.

The camera is a perspective tangent projection with stable inverse mapping and a 20°–120° field of view. Manual orientation is the only implementation. `ExternalOrientationSource` is an unimplemented boundary whose reading must state magnetic, true-north or unknown reference plus accuracy; this prevents a future sensor stream from silently masquerading as true north.

Typed links use `/cielo?object=<stable-id>&at=<ISO-8601 UTC>`. Home's Jupiter fixture and supported event bodies link into the same screen; unsupported meteor radiants do not pretend to be selectable bodies.
