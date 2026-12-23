# ADR 0006: retain astronomia behind the local engine boundary

- Status: accepted for Phase 3
- Date: 2026-12-23

## Context

Phase 2 used `astronomia` 1.1.1 as a Sun/Moon/Jupiter proof of concept. Phase 3 requires nine bodies, topocentric positions, distances, events, twilight and lunar illumination without per-calculation network traffic. Alternatives included an Android Kotlin platform channel to Astronomy Engine and Swiss Ephemeris.

## Decision

Retain the MIT-licensed pure-Dart package behind `AstronomyEngine`. Complete the missing transformations and numerical event search in the adapter, and approve outputs only through frozen JPL/USNO-derived fixtures. Do not introduce a second engine or platform channel while the current implementation satisfies the planning tolerances.

## Evidence

The 45-case Horizons matrix across five latitudes/seasons and all nine bodies measured maximum spherical position errors below `0.0083°` and distance error below `0.01%`. Solar/lunar event fixtures derived from one-minute Horizons elevations pass within 90 seconds. The implementation remains offline and Flutter-independent.

## Consequences

The APK keeps the sizeable VSOP87 tables but avoids native integration and platform divergence. Package maintenance/adoption, approximate Delta-T and lack of Earth-orientation updates remain risks. Occultation/eclipse/telescope-pointing use is explicitly unsupported. Reconsider an engine replacement if expanded dates, ancient/future epochs or precision use cases fail published gates; any replacement requires a new ADR and cross-engine regression matrix.
