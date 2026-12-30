# Data sources register

## Phase 11 additions

NASA GSFC's global eclipse list is used for 2026–2027 catalogue references;
local contacts and visibility are not copied or inferred. Planetary validation
uses developer-only JPL Horizons captures in
`apps/mobile/test/fixtures/phase11_horizons.json`; runtime code never queries
Horizons. The IMO meteor extract remains attributed calendar data; radiant drift
and personal rates remain unavailable unless documented by an authorized edition.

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
| [EOG Annual VNL V2.2](https://eogdata.mines.edu/products/vnl/) | Historical upward nighttime radiance | Bundled 2024 regional aggregate; intentional refresh only | Earth Observation Group, Payne Institute for Public Policy, Colorado School of Mines; CC BY 4.0. `average_masked`, 15″ EPSG:4326 source, nW/cm²/sr. Astravela bundles 300 area-weighted 1° cells for Mexico plus margin through the independent [data-geo distribution](https://data-geo.baobabtech.app/vnl). Not sky brightness, SQM or Bortle. |
| [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) | Low-resolution local map context | Bundled 1:110m regional extract | Public domain; no roads, parcels, terrain, routing or access/safety claims. |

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

# Phase 8 geospatial source record

Annual VIIRS Nighttime Lights V2.2 `average_masked`, year 2024, is the selected product. EOG describes a global 75°N–65°S 15-arc-second (~500 m at the equator) EPSG:4326 grid in nW/cm²/sr. It combines annual cloud-free observations and applies background/outlier masking; zero can mean below the mask/detection, not guaranteed absence of artificial light. The checked-in layer is an area-weighted mean of valued source-cell centres inside each 1° square. Its displayed analysis resolution is ~111 km, not 500 m and not a point measurement.

`tool/import_phase8_map_assets.dart` downloads Natural Earth from its official maintainer repository and queries only 300 bounded EOG-derived cells from data-geo, respecting 2,000 calls/hour, per-minute pacing and `Retry-After`. The distributor states its COG values match EOG and is explicitly independent/not endorsed. Runtime has no dependency on it.

- `eog_vnl_2024_mexico_1deg.json`: 48,677 bytes; SHA-256 `7A07DC4E98B58C6F3F4558397A1A253E560BABDA21B5DDF20D960C8AF0049CB0`.
- `natural_earth_countries_110m_region.geojson`: 90,416 bytes; SHA-256 `9EBA8EE53FE14CD2074F9B3FEAE3C30D42E99A7F59116585BF459D280D89A4D6`.
- Natural Earth upstream snapshot SHA-256: `6866C877D39CBA9C357620878839B336D569F8C662D3CFAB4CB1DBE2D39C977F`.

NASA Black Marble was evaluated as an atmospherically/lunar/terrain-corrected alternative but requires Earthdata-authenticated processing. The 2016 World Atlas models zenith artificial sky brightness, but its 2.9 GB GeoTIFF is request-access and CC BY-NC 4.0. Neither is bundled or represented by a placeholder control. OpenStreetMap public tiles are not used; their policy forbids treating the public service as unlimited/offline app infrastructure.
# Phase 10 provider contracts (2026-12-28)

ISS terrestrial context bundles the 838726-byte Natural Earth 1:110m country GeoJSON from `https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_110m_admin_0_countries.geojson` (retrieved 2026-12-28), SHA-256 `6866C877D39CBA9C357620878839B336D569F8C662D3CFAB4CB1DBE2D39C977F`. Natural Earth data are public domain; country outlines are generalized context, not authoritative disputed-boundary or navigation data. The asset is local and makes no runtime tile requests.

- NASA Science [APOD Basic](https://science.nasa.gov/wp-json/wp/v2/apod-basic), governed by the [current official API guide](https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf): ten publications per page, six-hour normalized metadata cache, HTTPS source/media links, explicit user loading. Original English and item credit/copyright are retained. [NASA media guidance](https://www.nasa.gov/nasa-brand-center/images-and-media/) does not grant rights to third-party APOD contributions. Cached images are device-local and may be evicted by the OS.
- CelesTrak [GP format documentation](https://celestrak.org/NORAD/documentation/gp-data-formats.php) and [usage policy](https://celestrak.org/usage-policy.php): only `CATNR=25544&FORMAT=CSV`, gzip, identifying User-Agent, two-hour persistent reuse even on manual refresh, one attempt per load. No observer coordinates are sent. OMM mean elements feed local SGP4; no telemetry claim.
- NASA/JPL [CAD v1.5](https://ssd-api.jpl.nasa.gov/doc/cad.html) and [API fair-use rules](https://ssd-api.jpl.nasa.gov/doc/index.php): one in-flight request, identifying User-Agent, six-hour cache, one attempt per load, explicit failure/stale handling. Query is Earth/NEO, 30 days, 0.05 au, maximum 20 records. Version and required columns are checked. Time is TDB; distance is AU, converted using 149597870.7 km/AU and a conventional 384400 km/LD. Diameter is never inferred from H.

All three clients use an eight-second timeout. APOD permits up to two attempts. No background refresh or startup query exists. Direct-client caches cannot provide a global rate limit; see ADR 0012 before public distribution. Dependencies added: `satellite_observer 1.0.1`, `cached_network_image 4.1.2`, `csv 6.0.0`, `url_launcher 6.3.3`; transitive versions are frozen in `pubspec.lock`.
