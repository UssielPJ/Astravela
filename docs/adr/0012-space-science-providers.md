# ADR 0012: explicit scientific-provider loading and local ISS propagation

Date: 2026-12-28. Status: accepted for Phase 10 implementation.

## Decision

Use independent typed APOD, ISS and NEO repositories behind Riverpod. Opening NASA does not load providers. An explicit action loads each provider, with independent error states and persistent normalized caches. No provider receives observer coordinates. The app continues to run without Firebase initialization.

APOD uses NASA Science APOD Basic, ten records per page, a six-hour metadata TTL and device-cached image bytes. Unknown media remain metadata with an original-source link. Text remains the original English because no reviewed translation mechanism is configured. Credits and copyright are preserved; absence of a copyright flag does not grant reuse rights.

ISS uses the single CelesTrak CSV/OMM record for NORAD 25544. Two-hour cache reuse also applies to manual refresh. Propagation uses pinned `satellite_observer 1.0.1`: SGP4/WGS-72 in TEME, WGS-84 observer and subpoint geometry. Elements older than three days are refused; the 48-hour pass window is clipped to this validity boundary. This is an application freshness policy, not an accuracy guarantee. No ISS notifications are enabled.

NEO uses NASA/JPL CAD v1.5, checks its version and required fields, serializes concurrent requests and caches six hours. Requests cover Earth, NEOs, the next 30 days, at most 20 records within 0.05 au. Nominal/min/max distances and optional diameter uncertainties remain separate. Calendar timestamps retain JPL's TDB label, without unsupported UTC conversion or impact-risk inference.

## Future shared cache

Before public distribution, evaluate a server-side normalized cache in the existing TypeScript backend: one allowlisted upstream request per provider/cache window, bounded schemas and payloads, conditional media links, request coalescing, exponential backoff, stale fallback, monitoring and per-client quotas. Public records must contain no observer locations. ISS pass calculation stays on-device. Provider permissions, capacity, hosting/egress cost, authentication/App Check and retention require owner review before deployment. No scheduled job, public proxy, Firebase rule change or billing was activated by this ADR.

## Consequences

Offline availability depends on previously loaded metadata/media. Independent provider outages do not suppress successful sections. A local cache cannot enforce fleet-wide upstream limits. APOD media availability and third-party rights can change. ISS prediction neglects weather, terrain, atmospheric extinction and apparent brightness. A MapLibre trajectory view is a planning visualization, not a navigation instrument.
