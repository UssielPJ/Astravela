# ADR 0008: Offline scientific planetarium

Status: accepted for Phase 5 (2026-12-23)

## Decision

Astravela ships a compact, reproducibly generated BSC5P bright-star asset and calculates the visible sky locally. Pure-Dart catalog, stellar-coordinate and perspective-projection contracts remain separate from Riverpod state and Flutter rendering. A `CustomPainter` renders immutable snapshots inside a `RepaintBoundary`; scientific calculations never occur in `paint`.

The initial camera is manual and true-north horizontal. A future orientation source must state magnetic/true/unknown north and accuracy; Phase 5 requests no sensors. Stars use catalog proper motion plus IAU 1976/Meeus precession to mean-of-date, while the existing independently validated engine supplies topocentric apparent solar-system positions. The UI exposes this frame difference rather than calling all coordinates apparent.

Astravela may draw its own explicitly educational asterism lines. It must not describe them as official IAU figures or invent official boundaries.

## Consequences

- The installed planetarium works without catalog/network requests and is deterministic for locality and UTC.
- The 518-star Johnson-V subset is intentionally incomplete and optimized for mobile overview use.
- No annual aberration/nutation/parallax/perspective acceleration is added to stellar places; it is not a pointing engine.
- Manual camera, accessible list and typed links precede sensors, AR or a heavy 3D engine.
- Catalog generation, source credit, scientific fixtures and renderer performance must stay reproducible and documented.
