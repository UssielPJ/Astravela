# Security and privacy

## Data minimization

The app creates no account and sends no telemetry. It declares coarse/fine foreground location but requests it only after **Usar mi ubicación**. Approximate permission remains valid; denial leaves manual search available. No background permission, continuous tracking or movement history exists. The selected location, elevation, accuracy and user-confirmed IANA timezone stay in local preferences with the cached forecast.

## Boundaries

- Mobile Firebase configuration is public configuration, not authorization. Server secrets use Secret Manager/environment variables.
- Firestore/Storage start deny-by-default. Public normalized data, private preferences and server notification jobs are separate trust zones.
- FCM send credentials never reach the client. Do not log coordinates, notification tokens, account identifiers or raw provider keys.
- Open-Meteo requests contain the selected locality coordinates. No address, account identifier, device identifier or provider key is sent. There is no background location collection.
- Sensor vectors and magnetic declination are processed on-device and are neither persisted nor sent. GPS coordinates are not written to application logs, screenshots, analytics or crash reports by Astravela.
- App Check complements authentication/rules; it does not replace either.

## Retention and rights

Define export/deletion before accounts. Saved locations remain local until sync is explicitly enabled. Server jobs should retain only the locality precision and duration needed. No analytics by default; consent and event-field review are prerequisites.

## Threats to test

Unauthorized preference access, public writes, enumeration, replay/duplicate notification jobs, malicious provider payloads, stale scientific data, secret leakage in builds/logs and location exposure through crash reports.
# Phase 4 privacy note

The event calendar adds no credentials, telemetry, background service, precise-location upload or permission. Calculated events, cache data and favorite event IDs stay on device. Notification data is a domain contract only; no OS permission is requested and no job is scheduled.

# Phase 6 permission and retention note

Android may return approximate coordinates even when fine permission is declared; the UI labels the permission precision and available horizontal accuracy rather than printing coordinates. A fix is acquired once per explicit action. Revocation, permanent denial, disabled services and timeout are recoverable states with manual fallback. Selecting a GPS-derived observer can cause the existing explicit forecast refresh to send its coordinates to Open-Meteo; the location sheet explains the local persistence and the weather provider boundary. Clearing application data removes the selected observer and cache.

# Phase 7 notification privacy and trust boundaries

Local reminder records and preferences stay in application storage and contain the locality label/timezone context but no raw coordinates. Notification permission is never requested at startup or by merely opening the centre. There is no background location, exact-alarm permission, account, analytics or Firebase token acquisition in the implemented path. Clearing app data removes local reminder history/preferences; Android may retain or remove scheduled alarms according to package lifecycle, and reconciliation cancels stale known requests when the app next runs.

Remote registration is opt-in and disabled without an authorized Firebase configuration. A future device registration may store only an authenticated owner ID, opaque token, platform, timestamps and bounded topic/subscription metadata; precise latitude/longitude is forbidden by schema and rules. Tokens and send credentials must never enter logs, screenshots, source control or client-readable documents. Payload routes are allowlisted and timestamps/expiry are validated. Public event documents are read-only to clients, owner documents require matching authentication, and notification jobs are server-only; emulator tests cover these boundaries. App Check is an additional gate, not a replacement for authentication/rules.

# Phase 8 map privacy

The Natural Earth base and EOG layer are packaged assets; opening, moving or zooming the map contacts no map/tile provider and sends no coordinate. The map does not request GPS, record navigation history or change the principal observer. Saved places, names and notes remain in SharedPreferences and are never synchronized with Firebase.

An explicit locality search sends the typed query to Open-Meteo Geocoding. An explicit conditions action sends the selected coordinate to Open-Meteo Forecast; it sends no account/device identifier or map history. The per-place 90-minute cache prevents repeat requests. Virtual astronomy stays on-device. Evidence must not contain private precise coordinates.
# Phase 10 outbound data

Explicit NASA loading contacts NASA Science, CelesTrak and NASA/JPL over HTTPS with public query parameters and an application User-Agent. These providers can see the device's public network address; no selected locality, private coordinates, account identifier or notification token is included. APOD images can contact the item's HTTPS media host. External source links open only after user interaction. Normalized metadata and cached images remain device-local. No credentials, additional permissions, backend deployment or Firestore-rule change are introduced.
