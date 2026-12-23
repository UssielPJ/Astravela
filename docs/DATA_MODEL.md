# Data model

Implemented pure-Dart contracts: `AstronomicalEvent`, `CelestialObject`, `ObserverLocation`, `Ephemeris`, `ObservationWindow`, `WeatherForecast`, `VisibilityAssessment`, `DataProvenance`, `AlertPreference` and `NotificationJob`.

## Shared rules

- Stable provider-qualified ID; timestamps stored as UTC; IANA timezone used at presentation.
- Measurement values require units in the field or type name. Nullable/explicit unknown replaces sentinel zero.
- Provenance carries source name/URL, retrieval and validity timestamps, data kind (`observed`, `forecast`, `calculated`, `editorial`, `demo`), quality and calculation version.
- Observer location includes accuracy when known. Precise coordinates must not enter logs/analytics.
- Forecast series do not interpolate absent source values silently.

## Future persistence split

`publicEvents`, `publicEphemerides`, `publicForecastSummaries` contain normalized reusable data only. `users/{uid}/preferences` and saved locations are private with owner-only rules. Notification jobs are server-only and idempotent. No collection exists yet; checked-in rules deny every request.

