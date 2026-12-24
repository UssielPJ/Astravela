# Phase 5 — offline scientific planetarium

## Outcome and acceptance criteria

Ship a usable offline planetarium without regressing the published Phase 4 app. The slice must use a reproducibly imported, redistributable real star subset; independently tested epoch/proper-motion/precession/horizontal transformations; a documented projection and manual camera; catalogued stars plus the existing nine solar-system bodies; optional horizon/grid/ecliptic/constellation layers; shared UTC simulation time; search/selection/deep links/favorites; an accessible list alternative; and measured rather than assumed performance. No GPS, sensors, AR or heavy 3D engine is allowed.

Before the Phase 5 commit, include one deliberately small, attributed IMO meteor-shower extract if the current policy and edition support it. ZHR must remain an ideal reference rate, never a personal prediction.

## Observed baseline

- Phase 4 is published at `31458d04667c194965108a4bfc8b2cb34c93a247`; local and `origin/main` hashes matched after push.
- Forty-two tests pass. The debug APK passed monthly-calendar, offline-cache, app-logcat and compact 1.3× text closure checks on `Medium_Phone`.
- `meeus-vsop87b-local-2` already supplies validated Sun, Moon and Mercury-through-Neptune positions but has no stellar catalog/position contract.
- The Cielo tab is a preview. No sensor permission or orientation stream exists.

## Source decisions

- IMO's current policy permits credited short extracts and requires edition/year, honest derived values, current data, no logo/endorsement and no full/substantial republication. Use only a small set of major showers from the current calendar.
- Gaia DR3 data are open and free with credit `ESA/Gaia/DPAC`, but archive endpoints were unavailable during implementation. The delivered source is the smaller reproducible HEASARC BSC5P/V/50 `V <= 4.0` subset, with a bounded IAU-name mapping and explicit age/precision limitations.
- IAU constellation boundaries are official regions; IAU does not define stick figures. Phase 5 may use clearly labelled Astravela asterism lines only when their source/reuse is documented. Otherwise ship names/boundaries independently or omit the line layer.

## Architecture decisions

- New `features/sky_map` feature split into catalog, stellar coordinates, projection, camera/time state, renderer, interaction/search and presentation.
- Pure Dart domain types own catalog coordinates and transforms. Widgets receive immutable render snapshots; no scientific calculation occurs in `paint` or widget rebuilds.
- Initial view is a perspective camera over horizontal unit vectors rendered with `CustomPainter` inside `RepaintBoundary`. This provides a bounded field of view, stable inverse projection and natural culling without a 3D dependency.
- Manual camera orientation is distinct from a future external true-north orientation contract. Below-horizon objects render only in explicit exploration mode.
- Cache snapshots by catalog version, observer, UTC bucket and layer/magnitude settings. Add isolates only if measurements justify them.

## Milestones

- [x] Freeze a small current IMO shower extract with attribution, validation and event adapter.
- [x] Add reproducible BSC5P import tool, normalized compact asset, manifest and credit evidence; document why Gaia was not used.
- [x] Implement stellar epoch/proper-motion/precession/apparent-vs-catalog/horizontal contracts and independent fixtures.
- [x] Implement perspective projection/unprojection, wrap/zenith/horizon tests and manual camera/external-orientation boundary.
- [x] Implement catalog/solar-system render snapshots, culling, magnitude hierarchy and non-photometric spectral color documentation.
- [x] Implement horizon/cardinals/grids/ecliptic and honest constellation layers.
- [x] Implement UTC/IANA simulation time, play speeds/range/current-time reset.
- [x] Implement search, selection, centering, detail sheet, typed deep links and accessible list. Catalog-object favorites are explicitly deferred; event favorites remain available.
- [x] Wire Home/events/Cielo navigation without sensors or unsafe solar pointing.
- [x] Add regression/domain/widget/offline/accessibility tests. Final AVD performance observation remains in the closure gate.
- [x] Update source/science/architecture/model/testing/roadmap/status docs and ADR.
- [x] Format, analyze, test, build, inspect/capture required AVD states, audit secrets/catalog/APK, commit and push Phase 5.

## Risks

- Gaia G magnitude is not Johnson V; the renderer and labels must identify the band and avoid mixing thresholds silently.
- Very bright Gaia sources can have saturation/astrometric caveats; the subset requires validation and nullable quality fields.
- Annual meteor peaks and radiant drift cannot be generalized from one reference coordinate without edition-specific rules.
- Apparent stellar places can require aberration/nutation beyond catalog-to-mean-of-date precession; the implemented accuracy class must be explicit.
- Labels and gestures can dominate frame cost even with a small catalog; measure in profile/debug context and report the context.

## Validation results

- Phase 4 closure gate: 42 tests passed; monthly/offline/logcat/compact 1.3× checks passed; commit/push hash `31458d04667c194965108a4bfc8b2cb34c93a247` verified.
- Phase 5: 48-test suite, final widget rerun, build and AVD inspection complete. APK SHA-256 is `F3FBA987D245590E840D744387A60C97308959ED76BC901CD25CF1603CF4FB69`. Published commit `4b9aa70a0a5f553c2729b9967cc589ec3c0d5a7c` matched `origin/main` after push.

## Unresolved questions

- Product name, Android namespace and code license remain provisional.
- A Gaia-only subset lacks many common names/spectral types; official cross-match scope must be intentionally bounded.
- Tablet/2× text/TalkBack and physical low-end device coverage remain broader release QA.

## Next safe actions

Persist sky-object favorites if prioritized, then broaden 2× text/TalkBack/tablet and profile-mode physical-device performance QA before any sensor, AR or official-boundary work.
