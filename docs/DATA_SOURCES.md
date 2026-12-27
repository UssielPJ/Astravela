# Data sources register

Open-Meteo is called only after the user explicitly selects a locality. Other providers remain research/validation candidates. Terms and limits were reviewed on 2026-12-23; re-check before commercial release.

| Provider | Intended use | Cadence/cache | Terms, cost and fallback |
|---|---|---|---|
| [NASA Open APIs](https://api.nasa.gov/) | DONKI/NeoWs and editorial APOD | Server ingestion; honor response rate headers | Default registered key 1,000/hour; `DEMO_KEY` 30/hour and 50/day. APOD moved to the Science WordPress API and legacy endpoint ended 2026-12-01. Media copyright must be checked item-by-item. |
| [JPL Horizons API](https://ssd-api.jpl.nasa.gov/doc/horizons.html) | Independent ephemeris validation | Frozen fixtures only; never runtime/per-user | API v1.3/DE441 fixtures for 9 bodies, 5 sites/instants, lunar illumination and Montemorelos solar/lunar events were retrieved 2026-12-23. Horizons remains a reference, not the runtime engine. |
| [USNO astronomical applications](https://aa.usno.navy.mil/data/api) | Independent phase, season and rise/set validation | Frozen fixtures only; never runtime/per-user | API v4.0.1 phase, season and one-day results were frozen during Phase 4. Defines solar center -0.8333° and geometric -6°/-12°/-18° twilight. |
| [JPL SSD APIs](https://ssd-api.jpl.nasa.gov/) | Small-body approaches/orbits | Periodic normalized ingestion | An approach is not visibility or hazard. Preserve solution epoch and uncertainty. |
| [NOAA SWPC](https://www.spaceweather.gov/content/data-access) | Solar/geospace products and aurora context | Match each product update; NCEI for archive | US public data unless third-party notice says otherwise; do not rebrand modified output as official. Kp alone does not imply local aurora visibility. |
| [IMO calendar](https://www.imo.net/files/data/calendar/cal2027.pdf) | Five major meteor-shower reference events | Bundled 2027 edition; review annually | Attributed short extract from the 37th edition: Quadrantids, Lyrids, eta Aquariids, Perseids and Geminids. No logo, endorsement or substantial/full-catalog republication. ZHR is an ideal reference rate, not a personal observed rate. |
| [CelesTrak GP data](https://celestrak.org/NORAD/documentation/gp-data-formats.php) | Satellite OMM/GP elements | Minimum 2-hour cache; compressed CSV preferred | Public access with strict usage policy. OMM/CSV supports 6+ digit catalog IDs; TLE no longer covers all objects. Back off at least 15 minutes on service errors. |
| [Open-Meteo Geocoding](https://open-meteo.com/en/docs/geocoding-api) | Manual locality, WGS84 coordinates, elevation and IANA timezone | Explicit search only; selected result persisted locally | Based on GeoNames; attribution shown in selector. No client key. GPS is not requested. |
| [Open-Meteo Forecast](https://open-meteo.com/en/docs) | 48 hourly temperature, humidity, total/low/mid/high clouds, wind, precipitation, visibility and dew point | 90-minute persistent cache; refresh on expiry/explicit action; stale offline fallback | Free endpoint is for non-commercial use with no uptime SLA. Open-Meteo and underlying datasets require attribution. Commercial plan/topology remains pending. Some fields are model-derived, not observations. |
| [HEASARC BSC5P / V/50](https://heasarc.gsfc.nasa.gov/W3Browse/catalog/bsc5p.html) | Reproducible 518-star Johnson-V bright subset | Versioned offline asset; regenerate intentionally | Query `V <= 4.0`; credit Hoffleit & Warren (1991) and NASA/GSFC HEASARC. Nullable catalog data preserved. BSC5P age and preliminary status are explicit. |
| [IAU Catalog of Star Names](https://www.pas.rochester.edu/~emamajek/WGSN/IAU-CSN.txt) | HR-to-common-name join when available | Bundled importer snapshot | 243 of 518 stars receive a name. IAU-produced list declares CC BY; the importer records the upstream snapshot, and Astravela does not claim current completeness. |
| VIIRS/NASA/NOAA | Dated night-light layer | Historical tile/version cache | Resolution/licence/attribution and derived Bortle method pending; never call real-time. |

The implemented Open-Meteo adapter uses an eight-second timeout, at most two attempts, short bounded backoff, schema/series-length validation, TTL, provenance and explicit cached/stale/unavailable results. A production backend cache is still recommended before scale; the current client cache prevents requests on rebuild and within its validity window.
# Phase 4 source decisions

- USNO API v4.0.1 is used only to freeze independent lunar-phase, season and rise/set validation fixtures; the app has no runtime USNO dependency.
- IMO's published reuse policy permits attributed extracts. Astravela does not ship the IMO catalog, logo or an implied endorsement; any future meteor adapter must preserve edition attribution and avoid full-catalog republication without approval.
- NOAA/SWPC, NASA/JPL and CelesTrak remain prospective typed providers. No live adapter or event is presented until licensing, schema stability, cache policy and reference tests are complete.
- Open-Meteo remains the only runtime network source and is not used to invent event times.

# Phase 5 source decisions

- Gaia DR3 was reviewed and remains a future candidate, but its archive endpoints were not reliably available during this implementation. Astravela did not fabricate or hand-copy a Gaia result; it selected the smaller HEASARC BSC5P source and documented that decision.
- `tool/import_bright_star_catalog.dart` records endpoints, selection, attribution and schema, validates IDs/ranges and emits the checked-in asset. Runtime never calls HEASARC or IAU.
- The IMO adapter intentionally contains five major 2027 showers only. Reference radiant and ZHR are edition data; radiant drift and local observability are explicitly unavailable.

# Phase 7 delivery providers

`flutter_local_notifications` is the implemented delivery adapter for local Android reminders; it is transport infrastructure, not a scientific source. Event truth continues to come from the validated local phase/season providers. Firebase Cloud Messaging and Cloud Functions are optional future delivery infrastructure only: no project configuration, device registration, remote send or scheduled function is active. Before activation, re-check current Firebase quotas/pricing, Cloud Scheduler billing, FCM platform requirements, authentication/App Check and data-retention terms.
