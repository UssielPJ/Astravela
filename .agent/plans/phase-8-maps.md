# Phase 8 — scientific regional maps and place planning

## Outcome and acceptance criteria

Replace the Maps preview with an offline-first geographic explorer using a legitimate local base and a real regional numeric night-radiance layer. Keep virtual exploration separate from the principal observer, support saved/compared places and invoke weather/astronomy only through explicit actions.

Completion requires deterministic geospatial tests, format/analyze/full Flutter suite, backend/rules regression, debug APK, emulator evidence, source/licence/integrity documentation, a private-data/artifact audit, commit/push and exact `HEAD`/`origin/main` equality. Coverage must remain labelled regional.

## Baseline

- Clean `HEAD` and `origin/main`: `b41998d589f3f870f9c7bf33c8f2259ff216c6a2`.
- Flutter baseline: 75 tests. Backend lint/build and 5 tests. Firestore emulator: 4 tests.
- Existing location, cached Open-Meteo weather, Meeus astronomy, planetarium, compass and notifications are reused.

## Decisions

- Use only `maplibre` 0.5.0. Do not add `maplibre_gl` or `flutter_map`.
- Use local Natural Earth 1:110m public-domain country geometry. Do not contact `tile.openstreetmap.org` or another tile service.
- Use EOG Annual VNL V2.2 `average_masked`, year 2024, CC BY 4.0. Preserve exact area-weighted numeric means from the underlying 15″ EPSG:4326 cells in a documented 1° analysis grid.
- Use the independent data-geo range-readable distribution/API only in the reproducible importer. Bundle 300 Mexico-plus-margin cells; make no runtime map-data request.
- Show annual upward satellite radiance and relative categories, never Bortle, SQM, ground sky brightness or real-time light pollution.
- Keep map selection virtual. Weather and astronomy require explicit user actions. A principal observer change requires a saved place with confirmed IANA timezone.
- Keep AstroScore DEMO.

## Milestones

- [x] Read instructions, verify synchronization and establish Flutter/backend/rules baseline.
- [x] Add reproducible Natural Earth and EOG regional assets with integrity/provenance metadata.
- [x] Implement map/grid/layer/place/comparison contracts and persistent places with deterministic tests.
- [x] Integrate map gestures, scale, selection, search, layer switch/opacity, legend, attribution and coverage/error states.
- [x] Add explicit weather/astronomy planning, virtual planetarium context, potential-zone exploration, comparison and principal-observer gate.
- [x] Complete documentation, full regressions, APK/emulator evidence, audit, commit and push.

## Scientific and product limits

- A 1° aggregate is much coarser than the 15″ source and is not a point reading.
- Natural Earth has no roads, terrain, routing, property or access information.
- Potential low-radiance cells are not observing sites and carry no access or safety claim.
- Street tiles, terrain, worldwide coverage, downloadable user regions and sky-brightness models remain unavailable pending provider/legal/performance review.
- Weather/elevation calls disclose an explicitly selected coordinate to Open-Meteo; the offline map itself discloses none.

## Validation evidence

- Baseline Flutter/backend/rules gates passed as above.
- Final format passed with 79 files unchanged, `flutter analyze` reported no issues and all 86 Flutter tests passed.
- Backend lint/build/5 tests and Firestore Emulator 4 tests passed; the final debug APK built successfully.
- AVD evidence covers the functional map, layer controls, explicit conditions, saved comparison, virtual sky, offline relaunch and red mode. The audit found no secret or forbidden generated artifact staged.
- Functional delivery was published as `2bed207d44d44100f02206cc33ae1be6939d73bf`; local `HEAD` and `origin/main` matched immediately after push.
