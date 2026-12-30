# Phase 11 — advanced astronomical events and local planning

## Outcome and acceptance

Implement the owner's 2026-12-29 Phase 11 brief (attachment
`14cbdfd6-e1fd-4a54-a3be-5f7f1d8146bf/pasted-text.txt`). Preserve Phase 10,
V2.2, offline operation, provider cadence, privacy and solar exclusion.
No Phase 12, Firebase deployment, billing or Play release.

Acceptance includes independently validated planetary events, authorized
meteor reference geometry, global eclipse references (local circumstances
only if separately validated), shared ISS passes in Agenda, phenomenon-specific
local windows, stable identities/filters/details and gated reminder reconciliation.
Full Flutter/backend/Firestore tests, analysis, format, APK, AVD evidence and
secret/artifact audit precede commit/push and remote verification.

## Observed baseline

- Clean worktree; HEAD, origin/main and live GitHub main all
  `7dfc81138adf31cc39b2999e4c4274d2ef0946b6`.
- Phase 10 functional commit: `8d28be5179818b6bb499aa1767ea06be5063c149`.
- 2026-12-29: existing `flutter test` reports 105 passing tests.
- Engine is topocentric at its public boundary; global event search must expose
  a separate geocentric contract, never use an arbitrary terrestrial observer.
- Existing localizer labels all non-lunar events as not requiring local
  visibility; fix this before adding global references.
- Existing weather window code treats missing precipitation as passing; retain
  unknown rather than favorable when requiring that factor.

## Milestones

1. Read sources/ADRs; freeze methods and tolerances before evaluating fixtures.
2. Pure bounded numerical search and geocentric coordinates; independent JPL
   fixtures, circular-angle and identity tests; no unvalidated UI activation.
3. Provider integration/cache, authorized meteor data, NASA eclipse references,
   broader existing SGP4 validation; no duplicate orbital engine or HTTP path.
4. Local profile/window assessment, Agenda/Home/details/Map/compass and gated
   reminders. Preserve TDB NEO records outside unsupported UTC event ingestion.
5. Full regression/backend/rules/build/AVD, documentation, audit, commit/push.

## Scientific gates fixed before Phase 11 fixture evaluation

- Initial validation scope: 2025–2027; claims outside it remain unavailable.
- Apparent geocentric equatorial/ecliptic directions: great-circle or wrapped
  longitude residual <= 0.12 degrees (existing engine planning gate).
- Event UTC versus independent Horizons series: conjunction/opposition <= 30
  minutes; angular minimum/elongation <= 60 minutes; angular value <= 0.12 deg.
  Timing is more sensitive than position near shallow extrema. These are
  planning gates, not occultation/eclipse/contact or minute-accuracy claims.
- Bracket spacing <= 6 h, refinement <= 1 s numerical width, searches <= 366 d.
  Numerical convergence is not physical accuracy. Reject discontinuity roots.
- ISS retains existing 8 s timing / 0.3 deg peak gates and 3-day expiry.
- Meteor coordinates without documented frame/drift do not justify a moving
  radiant or personal rates. Eclipse local geometry remains unavailable unless
  validated independently using an appropriate eclipse-specific method.

## Risks and next actions

Large multi-feature scope; record partial evidence honestly. Rights/availability
may constrain meteor expansion. Current approximate Delta-T and low-accuracy
solar term may limit event timing. Do not relax gates to conceal failures.
Read official source conventions, implement numerical core, freeze independent
fixtures and measure errors before registering a runtime event provider.
