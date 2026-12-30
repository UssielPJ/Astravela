# Architecture

## Phase 11 event flow

`GeocentricEphemeris` is separate from the topocentric astronomy contract.
`PlanetaryEventSearch` runs bounded batches outside Flutter paint. NASA global
eclipse references and the existing IMO extract use the normalized event
provider/cache path; neither creates local circumstances or per-frame traffic.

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

The mobile app is feature-first. Domain models have no Flutter, Firebase or transport dependency. Screens observe controllers, which consume repository interfaces. The editorial event/object repository remains deterministic and DEMO. Manual search and one-shot automatic location are independent sources; neither activates on startup.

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

The camera is a perspective tangent projection with stable inverse mapping and a 20°–120° field of view. Manual gestures remain the permanent fallback. `PhysicalOrientationSource` is implemented by a narrow Kotlin `SensorManager` EventChannel and an injectable simulator. `OrientationController` owns one active subscription, vector slerp, declination correction and lifecycle cancellation; Cielo consumes only resolved horizontal orientation.

Typed links use `/cielo?object=<stable-id>&at=<ISO-8601 UTC>`. Home's Jupiter fixture and supported event bodies link into the same screen; unsupported meteor radiants do not pretend to be selectable bodies.

# Phase 6 location and sensor flow

`AutomaticLocationSource` exposes a one-shot result with WGS84 position, nullable altitude/accuracies, timestamp and approximate/precise/unknown permission precision. `GeolocatorLocationSource` maps Android service, denial, permanent denial and timeout states. A successful fix is not persisted until the user confirms a bundled-database IANA timezone. The GPS fix is not treated as a locality name or timezone source.

Android chooses `TYPE_ROTATION_VECTOR`, falling back to `TYPE_GEOMAGNETIC_ROTATION_VECTOR`, and reports the separate gyro/accelerometer/magnetometer/gravity capabilities. The native 3×3 rotation matrix maps device axes into east, magnetic north and up. Astravela defines the sight line as rear-camera device `−Z`; display rotation remaps the screen-top vector while leaving that physical sight line unchanged. Dart converts both vectors to magnetic azimuth/elevation/roll, applies Android `GeomagneticField` east-positive declination once, and marks Android unreliable/low accuracy and old samples honestly.

The compass compares the true-north sight line to an already calculated `SkyObjectSnapshot`. Circular azimuth delta handles north wrap; three-dimensional separation controls alignment and near-zenith behavior. Directional guidance is suppressed for the Sun and targets within the documented solar exclusion guard. `/brujula?object=<stable-id>&at=<ISO-8601 UTC>` preserves target/time context.

# Phase 7 notification flow

The `notifications` feature keeps domain rules independent of Flutter, Android and Firebase. `NotificationRuleEngine` accepts only supported precise non-DEMO events and produces deterministic records from event ID, source revision, advance and IANA zone. `NotificationCoordinator` reconciles persisted intent with platform pending requests using a 180-day horizon, at most 64 pending alarms and at most four reminders per UTC day. Expired records are marked without late catch-up delivery.

`FlutterLocalNotificationProvider` is the only platform adapter. It initializes channels without asking permission, schedules `inexactAllowWhileIdle`, restores scheduled receivers after reboot/app replacement and reports a typed tap through an allowlisted deep link. Opening `/alertas` never requests permission; an explicit test or supported reminder action may do so. Schedule acceptance, app-observed display/test and read state are separate concepts.

`FirebaseRemoteNotificationProvider` is dormant unless Firebase was explicitly initialized elsewhere. The application performs no Firebase initialization, token request or registration at startup. The backend `NotificationJobProcessor` uses injected store/sender boundaries, deterministic idempotency keys and claim leases; tests use an in-memory store and mock sender. No scheduled function is exported and no production project is configured or deployed.

# Phase 8 map flow

`AssetMapDatasetRepository` decodes two bounded local assets: Natural Earth 1:110m regional context and a 300-cell EOG VNL grid. Domain types retain WGS84 bounds, numeric nW/cm²/sr values, source/effective resolution and explicit missing coverage; they do not depend on MapLibre. Presentation converts immutable country/cell shapes to declarative layers. No tile or map-provider request occurs at runtime.

`MapController` owns virtual selection, layer visibility/opacity, local saved places and comparison. Map gestures only update state. Open-Meteo and the astronomy engine run after explicit actions, never per frame or pan. Forecast cache keys are per location. A virtual observer can open Cielo without changing the persisted principal observer, and physical sensor tracking is hidden in that context. Promoting a saved place requires a confirmed IANA timezone and a separate action.

# Phase 9 presentation flow

Phase 9 changes presentation boundaries only. `AstravelaTokens` maps the V2.2 semantic palette, local typography, spacing and red-mode equivalents into one `ThemeExtension`; reusable band and metric widgets consume those tokens. The five-destination shell maps Inicio, Mapa, Luz, NASA and Agenda onto existing routes, with `/nasa` added and all secondary/deep-link routes retained.

Home, sky, maps and events continue to observe their existing Riverpod controllers. The redesign does not add provider calls or alter astronomy, VIIRS, location, orientation, weather or notification contracts. `NasaScreen` is deliberately presentation-only and renders unavailable states; it owns no repository, HTTP client, key or startup task. This preserves the dependency direction `presentation → controller → repository/domain` and prevents a visual fixture from becoming runtime data.
# Phase 10 scientific-provider boundary

`features/nasa` separates pure domain models, three independent provider repositories, local ISS propagation, a Riverpod coordinator and presentation/detail routes. The coordinator starts idle and loads only after a user action. Repository caches retain normalized data and timestamps; ISS observer coordinates are consumed only locally. APOD image bytes use a device cache. Detail routes reuse loaded state and show an unavailable state when entered without it. ADR 0012 evaluates the future shared TypeScript cache without activating infrastructure.
