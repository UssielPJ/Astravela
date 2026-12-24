# ADR 0007: Local-first event calendar

Status: accepted for Phase 4 (2026-12-23)

## Decision

Astravela calculates principal lunar phases and equinoxes/solstices locally, normalizes them as immutable events, and stores a bounded JSON cache plus favorite identifiers. A repository merges providers by stable identity and semantic key; newer updates and cancellations win. Provider failures may expose valid cached data with explicit staleness.

Local visibility is evaluated only when the validated astronomy engine supports the required geometry. Unknown is never converted to not visible. External eclipse, meteor, satellite, occultation and space-weather catalogs remain typed future providers until source terms, schemas and independent fixtures are approved.

## Consequences

- The calendar works without credentials or a network connection.
- Current functional categories are lunar phases and seasons; the UI must not imply broader coverage.
- Phase instants use Meeus Chapter 49 with an approximate Delta-T conversion and are checked against frozen USNO references.
- Favorites are local, non-sensitive preferences. Notification jobs are contracts only; no permission or scheduling side effect is introduced.
