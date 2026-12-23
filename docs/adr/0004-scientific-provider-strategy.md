# ADR 0004 — Normalize, cache and independently validate science

Status: accepted. External payloads are normalized behind repository contracts with provenance/TTL. Reusable data is ingested and cached rather than queried per user/frame. JPL Horizons is a reference oracle, not the high-frequency mobile backend. Local astronomy and SGP4 engines require independent fixtures/tolerances before user-facing claims. Missing values remain unknown, never fabricated or coerced to zero.

