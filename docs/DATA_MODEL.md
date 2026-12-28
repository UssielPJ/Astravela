# Data model

Implemented pure-Dart contracts include `ObserverLocation`, `WeatherForecast`, `WeatherHour`, `WeatherLoadResult`, `AstronomicalEvent`, `CelestialObject`, `Ephemeris`, `ObservationWindow`, `VisibilityAssessment`, `DataProvenance`, `BodyPosition`, equatorial/horizontal coordinates, `AstroScoreAssessment`, `AlertPreferences`, `NotificationRecord` and `NotificationJob`.

## Shared rules

- Stable provider-qualified ID; timestamps stored as UTC; IANA timezone used at presentation.
- Measurement values require units in the field or type name. Nullable/explicit unknown replaces sentinel zero.
- Provenance carries source name/URL, retrieval and validity timestamps, data kind (`observed`, `forecast`, `calculated`, `editorial`, `demo`), quality and calculation version.
- Observer location includes provider ID, locality label, WGS84 latitude/longitude, optional elevation, IANA timezone and optional accuracy. It is stored only after explicit manual selection or explicit one-shot GPS plus IANA confirmation. Precise coordinates must not enter logs/analytics.
- Forecast series do not interpolate absent source values silently.
- Weather measurements are nullable and unit-bearing by field name: Celsius, percent, km/h, degrees, millimetres and metres. Provider arrays must align exactly with UTC timestamps.
- Cache freshness (`live`, `cached`, `stale`) is separate from forecast provenance (`forecast`). Cached does not mean observed; stale does not become zero.
- Astronomy coordinates state frame/epoch/refraction. Azimuth is degrees clockwise from true north in `[0, 360)` and elevation is degrees from the geometric horizon.

## Future persistence split

`publicEvents`, `publicEphemerides`, `publicForecastSummaries` contain normalized reusable data only. `users/{uid}/preferences`, subscriptions and device registrations are private with owner-only rules. Notification jobs are server-only and idempotent. These are schemas and emulator-tested authorization boundaries only; no production collection/project exists.

## Phase 3 astronomy

`BodyPosition` records UTC instant, body, topocentric apparent-of-date equatorial coordinates, airless/refraction-labelled true-north horizontal coordinates, observer distance in AU and calculated provenance. `RiseSetTransit` carries nullable events plus an explicit `normal`, `alwaysAbove` or `alwaysBelow` state; absence is never serialized as midnight. `TwilightTimes` stores local-day UTC bounds, solar events, civil/nautical/astronomical crossings and zero or more darkness intervals.

`LunarIllumination` keeps disk fraction, phase angle, phase-cycle elongation and waxing state as separate values. `ObservationSample` joins a target position, Moon position, darkness state and an optional existing `WeatherHour`; `ObservationWindowResult` contains separate geometric and weather-estimated windows plus weather coverage.

Home `ObservationHour` may contain calculated Sun/Moon azimuth/elevation, lunar fraction, darkness state and seven planetary summaries. Null means unavailable; it is not converted to zero. `DailyAstronomySummary` presents validated civil-day solar events and the engine method version without exposing package types.
# Phase 4 event model

`AstronomicalEvent` records stable ID, type, title/description, start/peak/end UTC, temporal precision, global/local scope, status, importance, provenance, source update time, uncertainty, local assessment and typed details. Principal phases and seasons have dedicated details. Cache serialization is version-tolerant and favorites persist only event IDs. `NotificationJob` now carries timezone, advance, category, event status, favorite state and source revision, but no scheduler is active.

# Phase 5 catalog and sky model

`StarCatalog` contains a schema/version/source manifest and immutable `StarCatalogEntry` values keyed by stable `HR n` identity. Catalog right ascension/declination, epoch, Johnson V, proper motion, parallax, spectral type, B−V, designation and common name remain separately typed and nullable where the source is unknown.

`StellarPosition` preserves both source catalog coordinates and calculated mean-of-date coordinates plus airless true-north horizontal coordinates. `SkyObjectSnapshot` normalizes stars and solar-system bodies for rendering while retaining object kind, source/frame, magnitude/distance when known and the underlying typed record. `SkyCamera`, `SkyLayers`, `SkyCurve` and `SkyMapState` own projection/state without becoming domain-source records. Unknown magnitude or distance never becomes zero.

`MeteorShowerEventDetails` records IAU shower code, reference radiant, ideal reference ZHR/qualifier and catalog edition. It does not contain a predicted personal count or invented local visibility.

# Phase 6 location and orientation model

`AutomaticLocationFix` keeps WGS84 latitude/longitude, nullable elevation, horizontal/vertical accuracy in metres, UTC measurement timestamp and approximate/precise/unknown permission precision. Acquisition status is separate from a fix; denial, permanent denial, disabled service, timeout and unavailable are not encoded as coordinates. Only the resulting `ObserverLocation` is persisted; no movement history exists.

`RawOrientationReading` is an east/magnetic-north/up rear-sight unit vector plus a display-rotation-aware screen-top vector, Android accuracy, UTC sample time and source. `PhysicalOrientation` adds azimuth/elevation/roll, magnetic/true/unknown reference, quality, optional applied declination and provenance. `OrientationCapabilities` records each relevant hardware sensor independently. No field claims degrees of sensor uncertainty because Android does not provide one here.

# Phase 7 notification model

`NotificationRecord` preserves stable/platform IDs, category, priority, title/body, event/source revision, scheduled/event UTC instants, expiration, captured IANA presentation zone, advance, provenance, schedule/read state, local/remote origin and a typed deep link. The local store is bounded to 200 records. A platform-scheduled record is not evidence of display or human receipt.

`AlertPreferences` stores enabled supported categories, sound/vibration, optional quiet hours and explicit remote opt-in. Quiet hours are evaluated in the record's IANA zone. Unsupported categories are retained as unavailable product choices rather than silently generating DEMO alerts. `RemoteNotificationPayload` validates schema version, known enum values, bounded timestamps/expiry and allowlisted routes before conversion.

# Phase 8 map and place model

`LightGrid` identifies dataset year, original unit, source resolution, analysis-cell size, notice and immutable `LightCell` values. Each cell keeps WGS84 west/south bounds, area-weighted mean radiance, lit share and valued source-cell count. Lookup is half-open at east/north boundaries; outside coverage returns null, never zero. `LightLevel` is a relative display category only and is not Bortle.

`MapPoint` is a virtual WGS84 coordinate with pure great-circle distance. `SavedObservationPlace` has a stable coordinate-derived ID, user name/note, creation time, optional elevation and optional confirmed IANA timezone. Places remain in local preferences. `PlaceConditions` retains forecast/freshness, while `PlaceAstronomy` retains twilight, lunar rise/set/illumination and planet-above-horizon count. Historical radiance, forecast weather and calculated astronomy remain separate.
