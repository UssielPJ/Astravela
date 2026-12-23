# Data sources register

No provider is called by the Phase 1 app. Terms and limits were reviewed on 2026-12-22; re-check before integration.

| Provider | Intended use | Cadence/cache | Terms, cost and fallback |
|---|---|---|---|
| [NASA Open APIs](https://api.nasa.gov/) | DONKI/NeoWs and editorial APOD | Server ingestion; honor response rate headers | Default registered key 1,000/hour; `DEMO_KEY` 30/hour and 50/day. APOD moved to the Science WordPress API and legacy endpoint ended 2026-12-01. Media copyright must be checked item-by-item. |
| [JPL Horizons API](https://ssd-api.jpl.nasa.gov/doc/horizons.html) | Reference ephemerides and validation | Cached fixtures; no per-user/per-frame query | Free public service; usage/attribution conditions must be rechecked before automation. Local validated engine is runtime fallback. |
| [JPL SSD APIs](https://ssd-api.jpl.nasa.gov/) | Small-body approaches/orbits | Periodic normalized ingestion | An approach is not visibility or hazard. Preserve solution epoch and uncertainty. |
| [NOAA SWPC](https://www.spaceweather.gov/content/data-access) | Solar/geospace products and aurora context | Match each product update; NCEI for archive | US public data unless third-party notice says otherwise; do not rebrand modified output as official. Kp alone does not imply local aurora visibility. |
| [IMO calendar](https://www.imo.net/calendar/) | Meteor-shower reference | Annual/when revised | Reuse permission/licence is **pending verification**. ZHR is not a personal observed rate. |
| [CelesTrak GP data](https://celestrak.org/NORAD/documentation/gp-data-formats.php) | Satellite OMM/GP elements | Minimum 2-hour cache; compressed CSV preferred | Public access with strict usage policy. OMM/CSV supports 6+ digit catalog IDs; TLE no longer covers all objects. Back off at least 15 minutes on service errors. |
| [Open-Meteo](https://open-meteo.com/en/pricing) | Hourly weather candidate | Cache by run/location; show model issue time | Free API is non-commercial, 10,000 calls/day, no uptime SLA. Underlying open data requires CC BY 4.0 attribution. Commercial plan decision pending. |
| Gaia/ESA, Hipparcos | Optimized star subset | Versioned offline catalog | Dataset-specific licence/attribution and proper-motion/epoch review pending. |
| VIIRS/NASA/NOAA | Dated night-light layer | Historical tile/version cache | Resolution/licence/attribution and derived Bortle method pending; never call real-time. |

Every adapter needs timeout, bounded retries, backoff, TTL, source/version fields and an explicit stale/unavailable result. A backend cache prevents one external request per user.

