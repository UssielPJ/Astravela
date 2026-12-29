# Phase 10 — APOD, ISS and NEO scientific providers

## Outcome and acceptance criteria

Turn the existing honest NASA placeholder into an explicit, user-triggered V2.2 experience backed by current NASA Science APOD, CelesTrak GP/OMM and NASA/JPL SBDB CAD data. Preserve every Phase 1–9 capability and boundary. A successful delivery includes typed domain/data/application layers, persistent provider-specific caches and stale fallback, strict schema/provenance handling, validated local ISS propagation and pass geometry, APOD archive/media/detail handling, NEO approach detail without hazard inference, deterministic tests, a debug APK/AVD inspection, updated source/science/security/architecture/testing documentation, an audited commit and a verified push. Do not deploy backend/Firebase, publish an APK or start Phase 11.

## Observed baseline

- On 2026-12-28 local `HEAD` and `origin/main` match Phase 9 delivery `f2a58e77a3b2b2596b29998108d2751b03f20077`; the worktree is clean.
- The complete unchanged Flutter suite passes 90 tests. NASA currently renders only honest unavailable bands and makes no request.
- Existing `ResilientHttpClient`, `KeyValueStore`, Riverpod providers, go_router shell, selected `ObserverLocation`, MapLibre dependency and V2.2 tokens are reusable seams.
- NASA Science APOD Basic is the current primary API. The inspected list response contains date, post ID, title, permalink, normalized media type, explanation, credit, copyright, alt text, post URL, full-size image URL and generated HTML fields.
- CelesTrak's documented single-object query is `gp.php?CATNR=25544&FORMAT=CSV`. The inspected response is one OMM-keyed CSV row in TEME/UTC/SGP4 terms. Policy says request compression, download only needed data, prefer CSV and do not fetch GP more frequently than its two-hour update cadence.
- NASA/JPL CAD API v1.5 requires checking the signature/version, serial requests, an application-specific User-Agent and cache/reuse. Its close-approach time is TDB, distances are AU, nominal/min/max values are separate, and optional diameter/uncertainty may be null.
- NASA media are generally reusable for informational purposes with acknowledgement, but APOD can contain credited third-party copyrighted work. Per-item credit/copyright and original-link access must remain visible; no public-domain assumption is permitted.

## Decisions and rationale

- Network access is never initiated by app startup or widget rebuild. Explicit **Cargar/Actualizar fuentes** actions check local cache before contacting providers. In-flight coordinator operations are deduplicated.
- Keep provider repositories independent and cache their normalized payloads in local preferences: APOD 6 hours, ISS GP at least 2 hours, and NEO 6 hours. A failed refresh returns labelled stale cache when schema-valid data exists.
- Use APOD Basic JSON with pages capped at 25; never use the retired legacy APOD endpoint. Show original English content and source link. Spanish translation remains unavailable until a reviewed reliable translation provider exists.
- Use CelesTrak OMM/CSV directly and map its mean elements into a maintained pure-Dart SGP4 seam. Treat propagated position as an estimate, never measured telemetry. Elements older than three days block position/pass claims even if retained for diagnostics.
- Use WGS-72 inside SGP4, WGS-84 observer/subpoint geometry, TEME propagation and UTC inputs. Calculate both geometric horizon passes (`0°`) and potential naked-eye visibility (observer in civil darkness plus sunlit satellite) and label them separately. Do not create ISS reminder events in Phase 10.
- Use JPL CAD `neo=true`, Earth, 30-day horizon, `dist-max=0.05`, `diameter=true`, a bounded result count and `sort=date`. Convert AU to km and lunar distances using documented constants while retaining the original nominal/min/max values and TDB time label. Never infer visibility or impact risk.
- APOD image bytes use a bounded device cache; normalized metadata cache remains authoritative for freshness/offline state. Video/iframe/other media render metadata and an external-source action rather than an embedded autoplay surface.
- Add detail routes for APOD, ISS map/trajectory and NEO objects. Preserve the approved V2.2 composition and all existing compatibility routes.
- Evaluate but do not activate shared TypeScript/Firebase cache infrastructure. Public scale, provider proxying, secrets, billing and deployment remain separate approvals.

## Milestones

- [x] Read the complete request and mandatory repository sources; verify clean synchronized baseline and 90 Flutter tests.
- [x] Verify current official APOD, CelesTrak, JPL and NASA media policies; inspect representative live schemas without persisting private data.
- [x] Add dependencies, typed models, provider clients, schema validation, cache/freshness/error contracts and deterministic fixtures.
- [x] Implement and independently gate SGP4/coordinate/pass calculations, daytime visibility rejection and stale-element refusal; broader visibility/epoch fixtures remain release work.
- [x] Implement Riverpod coordination, explicit refresh/deduplication and location-aware ISS calculations without startup traffic.
- [x] Build V2.2 NASA overview plus APOD viewer/archive, ISS trajectory/map/pass detail and NEO detail.
- [x] Add adapter/cache/offline/error/unit/provenance/orbit/widget tests while retaining the Phase 9 suite and existing timezone tests.
- [x] Update ADR, DATA_SOURCES, ASTRONOMY, ARCHITECTURE, ROADMAP, SECURITY_PRIVACY, TESTING and PROJECT_STATUS.
- [x] Run final source format/analyze/test/backend/rules/build/security/artifact gates; install/inspect on the Android AVD and capture Phase 10 evidence. Root formatter limitation is recorded.
- [x] Commit, push to `origin/main`, verify exact local/remote match and stop before Phase 11. Functional delivery: `8d28be5179818b6bb499aa1767ea06be5063c149`; both refs matched after push.

## Risks and boundaries

- APOD payloads and remote media can change or disappear; cache and UI must tolerate unknown media, missing optional fields and copyrighted third-party credits.
- Fresh SGP4 output can still differ from the real spacecraft by kilometres as GP elements age. No result is telemetry or suitable for collision avoidance, pointing or operational scheduling.
- Pass visibility is a geometric planning estimate. Clouds, terrain, local obstruction, atmospheric extinction and actual brightness are absent.
- JPL CAD calendar times are TDB, not local civil times. Avoid silently relabelling them UTC; preserve the time scale in UI and documentation.
- Direct mobile clients cannot provide a globally shared provider cache. Local bounded caches are acceptable for this phase; production scale requires an approved shared backend topology.
- Physical-device network, low-end performance, complete TalkBack traversal and commercial/licensing approval remain release gates.

## Validation commands and actual results

- Baseline `flutter test`: passed 90 tests on 2026-12-28.
- Full suite: 105 passing tests; analyzer clean. Source formatter: 91 unchanged files (`lib test tool`); root traversal hits an inaccessible generated Gradle path on Windows.
- Backend: five passing tests; local Firestore Emulator: four passing tests with JDK 25 in JAVA_HOME and PATH.
- Final debug build passed in 50.9 seconds; APK identity is recorded in PROJECT_STATUS. AVD real APOD/ISS/JPL load, details, IANA pass display, world geometry and offline process-restart cache checks passed. Red-mode filter clipping was corrected and verified on the final APK. Process log scan and source/artifact audit passed.

## Unresolved questions

- No approved translation service exists. Phase 10 will retain original APOD text and label the language rather than perform unreliable automatic translation.
- Product name, Android namespace, code licence and public-provider commercial topology remain provisional.

## Next safe actions

Phase 10 delivered. Broader release QA and provider production-policy approval remain documented; await a separately authorized next phase.
