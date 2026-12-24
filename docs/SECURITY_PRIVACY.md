# Security and privacy

## Data minimization

The app requests no location permission, creates no account and sends no telemetry. A user may explicitly search and select a locality; its label, coordinates, elevation and IANA timezone stay in local preferences with the cached forecast. Future precise GPS is contextual, revocable and processed locally where possible. Display locality names rather than addresses; round/group coordinates when full precision is unnecessary.

## Boundaries

- Mobile Firebase configuration is public configuration, not authorization. Server secrets use Secret Manager/environment variables.
- Firestore/Storage start deny-by-default. Public normalized data, private preferences and server notification jobs are separate trust zones.
- FCM send credentials never reach the client. Do not log coordinates, notification tokens, account identifiers or raw provider keys.
- Open-Meteo requests contain the selected locality coordinates. No address, account identifier, device identifier or provider key is sent. There is no background location collection.
- App Check complements authentication/rules; it does not replace either.

## Retention and rights

Define export/deletion before accounts. Saved locations remain local until sync is explicitly enabled. Server jobs should retain only the locality precision and duration needed. No analytics by default; consent and event-field review are prerequisites.

## Threats to test

Unauthorized preference access, public writes, enumeration, replay/duplicate notification jobs, malicious provider payloads, stale scientific data, secret leakage in builds/logs and location exposure through crash reports.
# Phase 4 privacy note

The event calendar adds no credentials, telemetry, background service, precise-location upload or permission. Calculated events, cache data and favorite event IDs stay on device. Notification data is a domain contract only; no OS permission is requested and no job is scheduled.
